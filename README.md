# Backup Script

A Bash script that backs up a folder to a timestamped `.tar.gz`, deletes old backups, logs each run, and alerts through [Healthchecks.io](https://healthchecks.io) if something goes wrong. Built to run from cron.

## Features

- Timestamped archives, so backups never overwrite each other
- `set -euo pipefail` so errors stop the script instead of passing silently
- `flock` prevents overlapping runs
- Deletes backups older than 7 days, only after a new backup succeeds
- Logs to `~/backup.log`
- Pings Healthchecks.io on success and failure, and alerts if a run never reports in

## Setup

1. Make the script executable: `chmod +x backup.sh`
2. Create the folder to back up: `mkdir -p ~/important-data`
3. Add it to `crontab -e`, keeping the ping URL out of the script:
   ```
   HC_URL=https://hc-ping.com/YOUR-ID
   0 19 * * * /home/YOUR-USER/backup.sh
   ```

Settings (`SOURCE_DIR`, `RETENTION_DAYS`, `LOCK_FILE`) are variables at the top of the script. Backups go to `~/backups`.

## Usage

```bash
./backup.sh                                     # run without alerts
HC_URL=https://hc-ping.com/YOUR-ID ./backup.sh  # run with alerts
echo $?                                         # 0 = success
```

## Tested

Normal run, missing source folder, overlapping runs, rotation of old files, and success/failure alerts.

## Next improvements

- `trap ERR` for instant failure alerts on any error
- Check free disk space before backing up

## Security

Never commit your Healthchecks ping URL. Keep it in the crontab or an environment variable.
