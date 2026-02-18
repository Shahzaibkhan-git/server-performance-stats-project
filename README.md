# Project Page URL
https://roadmap.sh/projects/server-stats

# Server Performance Stats

A Bash script to analyze basic Linux server performance metrics from the command line.

## Project Goal

This project provides a single script, `server-stats.sh`, that prints a quick performance snapshot to help diagnose server health issues.

## Features

- Total CPU usage (percentage)
- Total memory usage (used vs free, with percentage)
- Total disk usage (used vs free, with percentage)
- Top 5 processes by CPU usage
- Top 5 processes by memory usage
- Extra system context (OS version, uptime, load average, logged-in user count)

## Requirements

- Linux system
- Bash shell
- Standard utilities available on most distros: `awk`, `ps`, `df`, `head`, `who`, `date`, `hostname`

No external packages are required.

## Files

- `server-stats.sh`: Main script

## Setup

1. Ensure the script is executable:

```bash
chmod +x server-stats.sh
```

2. Run the script:

```bash
./server-stats.sh
```

## Example Output

```text
Server Performance Stats
Timestamp: 2026-02-18 10:21:11 PKT
Hostname : aspire5
OS       : Ubuntu 24.04.3 LTS
Uptime   : up 16 minutes
Load Avg : 1.76 1.46 1.01
Users    : 1

==== CPU ====
Total CPU usage: 13.06%

==== Memory ====
Total: 15.40 GiB
Used : 6.12 GiB (39.72%)
Free : 9.28 GiB

==== Disk ====
Total: 91.17 GiB
Used : 62.94 GiB (69.04%)
Free : 28.23 GiB

==== Top 5 processes by CPU usage ====
    PID USER     COMMAND         %CPU %MEM
   4734 user     zoom            20.1  3.4
   7358 user     code            14.4  1.8
   ...

==== Top 5 processes by memory usage ====
    PID USER     COMMAND         %CPU %MEM
   9464 user     code             6.3  3.6
   4734 user     zoom            20.1  3.4
   ...
```

Values will differ by machine and runtime conditions.

## How It Works

- CPU usage is sampled from `/proc/stat` over a 1-second interval.
- Memory values are read from `/proc/meminfo` (`MemTotal`, `MemAvailable`).
- Disk usage is aggregated using `df -Pk`, excluding `tmpfs` and `devtmpfs`.
- Process lists are generated via `ps` sorted by `%CPU` and `%MEM`.

## Notes

- The script is read-only and safe to run on production systems.
- Output is intended for quick diagnostics, not long-term monitoring.

## Troubleshooting

- If execution fails, verify permissions:

```bash
ls -l server-stats.sh
```

- If a command is missing on a minimal distro, install the relevant base package (`procps`, `coreutils`, etc.).
- If user count appears unexpected, check `who` output directly:

```bash
who
```

## License

Use freely for learning and system administration practice.

## Run Globally (Optional)

You can expose the script as a global command (`server-stats`) so it works from any directory.

### Option 1: System-wide command (requires sudo)

```bash
cd /home/shahzebkhan/Downloads/server-performance-stats-project
chmod +x server-stats.sh
sudo ln -sf "$(pwd)/server-stats.sh" /usr/local/bin/server-stats
```

Test it:

```bash
command -v server-stats
cd /tmp
server-stats
```

### Option 2: User-only command (no sudo)

```bash
cd /home/shahzebkhan/Downloads/server-performance-stats-project
chmod +x server-stats.sh
mkdir -p ~/.local/bin
ln -sf "$(pwd)/server-stats.sh" ~/.local/bin/server-stats
```

If `server-stats` is not found, ensure `~/.local/bin` is included in your `PATH`.
