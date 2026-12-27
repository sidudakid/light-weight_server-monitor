# Linux Server Performance Stats (`server-stats.sh`)

A lightweight, zero-dependency Bash script to analyze and display key performance metrics on any Linux server. Built using native `/proc` interfaces and standard GNU core utilities—no external monitoring tools (`htop`, `sysstat`, `net-tools`) required.

*(Inspired by the [roadmap.sh DevOps Server Stats Project](https://roadmap.sh))*

---

## Features

- **System Overview:** OS version, system uptime, load averages (1m, 5m, 15m), currently logged-in users, and failed SSH login attempts.
- **Total CPU Usage:** Real-time CPU utilization calculated by sampling `/proc/stat` deltas.
- **Memory Usage:** Total, used, and available memory in MB along with exact percentages.
- **Disk Usage:** Aggregated physical/virtual storage usage in GB (automatically excludes `tmpfs`, `devtmpfs`, `squashfs`, and `overlay` mounts).
- **Top Processes:** Displays the top 5 most resource-intensive processes sorted by **CPU usage** and **Memory usage**.
``https://roadmap.sh/projects/server-stats``

---

## Quick Start

### 1. Clone the repository
```bash
git clone https://github.com<your-username>/server-performance-stats.git
cd server-performance-stats
```

### 2. Make the script executable
```bash
chmod +x server-stats.sh
```

### 3. Run the script
```bash
./server-stats.sh
```
*(Optional)* Run with `sudo ./server-stats.sh` to read restricted authentication logs (`/var/log/auth.log` or `/var/log/secure`) for failed login counts.

---

## Sample Output

```text
==========================================
 SYSTEM OVERVIEW
==========================================
OS Version      : Ubuntu 24.04.1 LTS
Uptime          : up 12 days, 4 hours, 18 minutes
Load Average    : 0.24, 0.31, 0.28 (1m, 5m, 15m)
Logged-in Users : 1 (ubuntu )
Failed Logins   : 3 (from /var/log/auth.log)

==========================================
 TOTAL CPU USAGE
==========================================
Total CPU Usage : 14.25%

==========================================
 TOTAL MEMORY USAGE
==========================================
Total Memory    : 7942 MB
Used Memory     : 2150 MB (27.07%)
Available/Free  : 5792 MB (72.93%)

==========================================
 TOTAL DISK USAGE
==========================================
Total Disk      : 50 GB
Used Disk       : 18 GB (36.00%)
Free Disk       : 32 GB (64.00%)

==========================================
 TOP 5 PROCESSES BY CPU USAGE
==========================================
    PID USER     %CPU %MEM COMMAND
   1420 www-data 12.4  3.1 nginx
    892 mysql     4.8 18.2 mysqld
   2104 root      1.2  0.5 systemd-journal
   3312 ubuntu    0.4  0.2 sshd
      1 root      0.1  0.1 systemd

==========================================
 TOP 5 PROCESSES BY MEMORY USAGE
==========================================
    PID USER     %MEM %CPU COMMAND
    892 mysql    18.2  4.8 mysqld
   1420 www-data  3.1 12.4 nginx
   1105 root      1.4  0.0 dockerd
   2104 root      0.5  1.2 systemd-journal
   3312 ubuntu    0.2  0.4 sshd
```

---

## Compatibility

Tested on major Linux distributions with `bash` 4.0+ and standard GNU utilities (`awk`, `ps`, `df`, `free`, `who`):
- Ubuntu / Debian
- RHEL / CentOS / Rocky Linux / AlmaLinux
- Amazon Linux 2 / 2023
- Arch Linux

---

## License

This project is open-source and available under the [MIT License](LICENSE).

https://roadmap.sh/projects/server-stats
