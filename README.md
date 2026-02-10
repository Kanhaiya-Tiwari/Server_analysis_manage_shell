# Simple Server Monitor

Simple monitoring script for your server. No fluff, just works.

## What It Does

- ✓ Checks CPU usage
- ✓ Checks Memory usage  
- ✓ Checks Disk space
- ✓ Checks if SSH is running
- ✓ Sends email alerts if something is wrong
- ✓ Logs everything to a file

## How to Use

### 1. Edit Configuration

```bash
nano config.sh
```

Change these 3 things:
- `CPU_THRESHOLD=80` (change 80 to your limit)
- `MEM_THRESHOLD=85` (change 85 to your limit)
- `DISK_THRESHOLD=90` (change 90 to your limit)
- `EMAIL="admin@example.com"` (put YOUR email address)

### 2. Make Script Executable

```bash
chmod +x monitor.sh
```

### 3. Run It Manually (Test)

```bash
./monitor.sh
```

Check the log:
```bash
cat /tmp/server_monitor.log
```

### 4. Add to Cron (Run Automatically Every 5 Minutes)

```bash
crontab -e
```

Add this line:
```
*/5 * * * * /path/to/monitor.sh
```

Replace `/path/to/` with actual path. For example:
```
*/5 * * * * /Users/kanha/Shell-project-cron/server-guardian/monitor.sh
```

## What Each Line Does

### Run every 5 minutes (all day)
```
*/5 * * * * /path/to/monitor.sh
```

### Run every 10 minutes  
```
*/10 * * * * /path/to/monitor.sh
```

### Run every hour
```
0 * * * * /path/to/monitor.sh
```

### Run only during work hours (9-17, Mon-Fri)
```
*/5 9-17 * * 1-5 /path/to/monitor.sh
```

## View Logs

```bash
# See last 10 lines
tail -10 /tmp/server_monitor.log

# Watch logs live
tail -f /tmp/server_monitor.log

# See everything
cat /tmp/server_monitor.log
```

## Understanding the Code

The script is simple:

1. **Check CPU** - Gets CPU usage, compares to threshold
2. **Check Memory** - Gets memory usage, compares to threshold
3. **Check Disk** - Gets disk usage, compares to threshold
4. **Check Services** - Is SSH running?
5. **Log It** - Write results to file
6. **Alert** - Send email if something is wrong

That's it. No fancy stuff.

## Make Alerts Work

To get email alerts, you need `mail` command installed:

**macOS:**
```bash
brew install mailx
```

**Ubuntu/Debian:**
```bash
sudo apt install mailutils
```

Then edit `monitor.sh` and change:
```bash
EMAIL="admin@example.com"
```

To your actual email.

## Common Issues

**Q: Script won't run**
- Did you run `chmod +x monitor.sh`?

**Q: Cron won't work**
- Use full path in crontab (not just `./monitor.sh`)
- Check cron logs: `log stream --predicate 'process == "cron"'` (macOS)

**Q: Email not sending**
- Did you install `mail` command?
- Did you set EMAIL in config.sh?

**Q: How do I stop it?**
- Remove from crontab: `crontab -e` and delete the line
- Or just delete the script

## That's All!

No complex setup. No 10 documentation files. Just a simple script that works.

Questions? Read the script - it's simple and has comments.
