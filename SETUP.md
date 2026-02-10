# SETUP GUIDE - Simple Server Monitor

## What You Have

3 files, that's all:
- `monitor.sh` - The monitoring script
- `config.sh` - Your settings (currently not used but here for reference)
- `README.md` - Instructions

## 30-Second Setup

### Step 1: Edit Your Email
```bash
nano monitor.sh
```

Find this line (around line 8):
```bash
EMAIL="admin@example.com"
```

Change to YOUR email:
```bash
EMAIL="yourname@gmail.com"
```

Press: `Ctrl+X`, then `Y`, then `Enter`

### Step 2: Test It
```bash
./monitor.sh
```

Check the log:
```bash
cat /tmp/server_monitor.log
```

You should see something like:
```
[2026-02-10 19:45:26] === System Check Started ===
[2026-02-10 19:45:26] CPU OK: 9.4%
[2026-02-10 19:45:26] Memory OK: 45%
[2026-02-10 19:45:26] Disk OK: 9%
[2026-02-10 19:45:26] === System Check Completed ===
```

### Step 3: Add to Cron (Auto-Run Every 5 Minutes)
```bash
crontab -e
```

Add this line at the end:
```bash
*/5 * * * * /Users/kanha/Shell-project-cron/server-guardian/monitor.sh
```

**If you're on a different path**, use:
```bash
*/5 * * * * /your/path/to/monitor.sh
```

Press: `Ctrl+X`, then `Y`, then `Enter`

### Done! ✓

Your server is now monitored every 5 minutes.

---

## Change Alert Levels

Edit `monitor.sh` and find these lines (around line 6-8):

```bash
CPU_THRESHOLD=80          # Alert if CPU > 80%
MEM_THRESHOLD=85          # Alert if Memory > 85%
DISK_THRESHOLD=90         # Alert if Disk > 90%
```

Change the numbers to what you want. For example:
- Make CPU alerts stricter: `CPU_THRESHOLD=70`
- Make Memory alerts stricter: `MEM_THRESHOLD=75`
- Make Disk alerts stricter: `DISK_THRESHOLD=85`

---

## Check If It's Working

```bash
# See the log
tail -f /tmp/server_monitor.log

# Check if it's in cron
crontab -l

# See cron running
log stream --predicate 'process == "cron"' | grep monitor
```

---

## Troubleshooting

**Q: "Permission denied"**
```bash
chmod +x monitor.sh
```

**Q: "Cron not running"**
Make sure you used the FULL PATH in crontab, not `./monitor.sh`

**Q: "Email not sending"**
Install mail first:
```bash
# macOS
brew install mailx

# Ubuntu/Debian
sudo apt install mailutils
```

**Q: "How do I stop it?"**
```bash
crontab -e
# Delete the line with monitor.sh
# Save and exit
```

---

## That's Really All

Just:
1. Change your email
2. Add to cron
3. Done

Check logs occasionally. When an alert happens, you'll get an email.

No complex stuff. No tons of files. Just monitoring that works.
