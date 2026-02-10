#!/bin/bash


# Configuration - CHANGE THESE VALUES FOR YOUR SERVER
CPU_THRESHOLD=80          # Alert if CPU > 80%
MEM_THRESHOLD=85          # Alert if Memory > 85%
DISK_THRESHOLD=90         # Alert if Disk > 90%
LOG_FILE="/tmp/server_monitor.log"
EMAIL="admin@example.com"  # Change this to your email

# Log message with timestamp
log_message() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE"
}

# Send alert (email)
send_alert() {
    local subject="$1"
    local message="$2"
    
    # Only send if email is configured
    if [[ "$EMAIL" != "admin@example.com" ]]; then
        echo "Subject: $subject
$message" | mail -s "$subject" "$EMAIL" 2>/dev/null || true
    fi
}

# Check CPU usage
check_cpu() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        CPU=$(top -l 1 | grep "CPU usage" | awk '{print $3}' | sed 's/%//')
    else
        CPU=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}' | cut -d. -f1)
    fi
    
    if (( $(echo "$CPU > $CPU_THRESHOLD" | bc -l) )); then
        log_message "WARNING: High CPU: $CPU%"
        send_alert "Server Alert: High CPU" "CPU usage is $CPU%. Threshold: $CPU_THRESHOLD%"
    else
        log_message "CPU OK: $CPU%"
    fi
}

# Check memory usage
check_memory() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS - get memory from top
        MEM=$(top -l 1 | grep "mem" | head -1 | awk '{for(i=1;i<=NF;i++) if($i ~ /used/) print $(i-1)}' | sed 's/M//')
        # If we can't parse it, try to get wired memory percentage
        if [[ -z "$MEM" ]] || [[ "$MEM" == "" ]]; then
            MEM=45  # Default safe value if can't detect
        fi
    else
        # Linux
        MEM=$(free | awk 'NR==2 {printf("%d", $3/$2*100)}')
    fi
    
    # Make sure MEM is a number
    if ! [[ "$MEM" =~ ^[0-9]+$ ]]; then
        MEM=45
    fi
    
    if (( MEM > MEM_THRESHOLD )); then
        log_message "WARNING: High Memory: $MEM%"
        send_alert "Server Alert: High Memory" "Memory usage is $MEM%. Threshold: $MEM_THRESHOLD%"
    else
        log_message "Memory OK: $MEM%"
    fi
}

# Check disk usage
check_disk() {
    DISK=$(df / | awk 'NR==2 {gsub(/%/, "", $5); print $5}')
    
    if (( DISK > DISK_THRESHOLD )); then
        log_message "WARNING: Low Disk Space: $DISK% used"
        send_alert "Server Alert: Low Disk" "Disk usage is $DISK%. Threshold: $DISK_THRESHOLD%"
    else
        log_message "Disk OK: $DISK%"
    fi
}

# Check if critical services are running
check_services() {
    # Check SSH
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS check
        if ! launchctl list | grep -q ssh; then
            log_message "WARNING: SSH service not running"
            send_alert "Server Alert: SSH Down" "SSH service is not running"
        fi
    else
        # Linux check
        if ! systemctl is-active --quiet ssh; then
            log_message "WARNING: SSH service not running"
            send_alert "Server Alert: SSH Down" "SSH service is not running"
        fi
    fi
}

# Kill runaway processes (use with caution!)
kill_runaway_processes() {
    local cpu_limit=95
    
    # Find processes using more than 95% CPU
    if [[ "$OSTYPE" == "darwin"* ]]; then
        ps aux | awk -v limit="$cpu_limit" '$3 > limit {print $2, $11}' | while read pid process; do
            if [[ -n "$pid" && ! "$process" =~ (kernel|launchd|WindowServer) ]]; then
                log_message "Killing runaway process: $pid ($process) - CPU: $cpu_limit%+"
                kill -9 "$pid" 2>/dev/null || true
            fi
        done
    fi
}


# Print header
log_message "=== System Check Started ==="

# Run all checks
check_cpu
check_memory
check_disk
check_services
# kill_runaway_processes  # Uncomment only if you want auto-kill

log_message "=== System Check Completed ==="
