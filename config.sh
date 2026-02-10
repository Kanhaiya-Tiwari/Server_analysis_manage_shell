# Simple Server Monitor Configuration
# Just change these values and restart the script

# Alert thresholds
CPU_THRESHOLD=80          # Warn if CPU usage > 80%
MEM_THRESHOLD=85          # Warn if Memory > 85%
DISK_THRESHOLD=90         # Warn if Disk > 90%

# Email for alerts (leave empty to disable)
EMAIL="admin@example.com"

# Log file location
LOG_FILE="/tmp/server_monitor.log"

# That's it! Just 6 settings. Everything else is automatic.
