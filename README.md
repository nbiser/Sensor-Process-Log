# sensors-log.sh

A small bash script that records your system's hardware sensor readings (temperatures in °F, fan speeds, voltages) and a list of the busiest running processes. It saves them to a text file in your home folder every 5 minutes.

## What it records

Each entry in the log looks like this:

```
===== 2026-12-08 09:35:00 =====
coretemp-isa-0000
Adapter: ISA adapter
Package id 0:  +118.4°F  (high = +176.0°F, crit = +212.0°F)
...

--- Running processes (sorted by CPU) ---
  PID USER     %CPU %MEM COMMAND
 1234 nathan    6.6  1.2 firefox
    1 root      0.4  0.0 systemd
...
```

The log file is `~/sensors_log.txt`. The script creates it on the first run and adds to the end of it after that.

## Requirements

- Linux with bash
- `lm-sensors` (provides the `sensors` command)
- `cron` (installed by default on most distributions)

Install and set up `lm-sensors` once:

```bash
sudo apt install lm-sensors
sudo sensors-detect    # answering yes to the defaults is fine
```

## Setup

1. Put the script somewhere it will stay, for example:

   ```bash
   mkdir -p ~/scripts
   mv sensors-log.sh ~/scripts/
   cd ~/scripts
   ```

2. Turn on automatic logging:

   ```bash
   bash sensors-log.sh --install
   ```

   This makes the script executable, adds a cron job that runs it every 5 minutes, and takes the first reading right away.

## Usage

| Command | What it does |
|---|---|
| `./sensors-log.sh` | Take one reading now |
| `./sensors-log.sh --install` | Start logging every 5 minutes |
| `./sensors-log.sh --uninstall` | Stop automatic logging (the log file is kept) |
| `tail -f ~/sensors_log.txt` | Watch new readings as they come in |
| `crontab -l` | Confirm the cron job is set up |

## Settings

These are near the top of the script:

- `LOG_FILE` is where the log is saved. The default is `~/sensors_log.txt`.
- `PROC_COUNT` is how many processes to record each time, busiest first. The default is `20`. Set it to `0` to record every process. A full list can be 200–300 lines per reading.

## Notes

- **Moving the script:** cron runs it from the path it was installed at. If you move it, run `--install` again from the new location. The old entry is replaced, so you won't get duplicates.
- **Editing the script:** changes take effect on the next run. You don't need to install again.
- **The %CPU column:** `ps` reports each process's average CPU use over its whole lifetime, not its use at that moment. A process that was busy earlier and is idle now can still rank high.
- **Log size:** with the default settings, each reading is about 40–60 lines, which is roughly 288 entries per day. Check the file now and then, or delete it to start fresh. The script makes a new one automatically.
- **The `PATH` line:** cron runs scripts with a very short list of program folders, so the script adds the standard ones to make sure it can find `sensors` and `ps`. It only affects the script while it runs.

## Troubleshooting

- **"'sensors' not found":** install `lm-sensors` (see Requirements).
- **No new entries appearing:** run `crontab -l` to check the job is listed, and make sure the path in it still points to the script.
- **`sensors` shows no readings:** run `sudo sensors-detect` again and reboot, or load the modules it suggests.
