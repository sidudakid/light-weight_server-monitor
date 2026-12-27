#!/usr/bin/env bash

# Helper function for clean section headers
print_header() {
    echo ""
    echo "=========================================="
    echo " $1"
    echo "=========================================="
}

# 1. STRETCH GOALS: SYSTEM OVERVIEW
print_header "SYSTEM OVERVIEW"

# OS Version (reads standard /etc/os-release available on modern distros)
if [ -f /etc/os-release ]; then
    OS_NAME=$(grep -E '^PRETTY_NAME=' /etc/os-release | cut -d'"' -f2)
else
    OS_NAME=$(uname -srm)
fi
echo "OS Version      : $OS_NAME"

# Uptime & Load Average
UPTIME_PRETTY=$(uptime -p 2>/dev/null || uptime | awk -F'( |,|:)+' '{print $6,$7",",$8,"hours,",$9,"minutes"}')
LOAD_AVG=$(awk '{print $1", "$2", "$3}' /proc/loadavg)
echo "Uptime          : $UPTIME_PRETTY"
echo "Load Average    : $LOAD_AVG (1m, 5m, 15m)"

# Logged-in Users
LOGGED_USERS=$(who | awk '{print $1}' | sort -u | tr '\n' ' ')
USER_COUNT=$(who | wc -l)
echo "Logged-in Users : $USER_COUNT (${LOGGED_USERS:-None})"

# Failed Login Attempts (checks standard auth logs; requires sudo/root on some distros)
if [ -r /var/log/auth.log ]; then
    FAILED_LOGINS=$(grep -c "Failed password" /var/log/auth.log 2>/dev/null || echo 0)
    echo "Failed Logins   : $FAILED_LOGINS (from /var/log/auth.log)"
elif [ -r /var/log/secure ]; then
    FAILED_LOGINS=$(grep -c "Failed password" /var/log/secure 2>/dev/null || echo 0)
    echo "Failed Logins   : $FAILED_LOGINS (from /var/log/secure)"
else
    echo "Failed Logins   : Permission denied or log unavailable (try running with sudo)"
fi

# 2. TOTAL CPU USAGE
print_header "TOTAL CPU USAGE"
# Takes two /proc/stat snapshots 1 second apart for accurate live CPU usage
CPU_USAGE=$(awk '/^cpu / {
    idle=$5+$6; total=$2+$3+$4+$5+$6+$7+$8;
    if (NR==1) { i1=idle; t1=total }
    else { printf "%.2f%%", (1 - (idle-i1)/(total-t1)) * 100 }
}' <(grep '^cpu ' /proc/stat; sleep 1; grep '^cpu ' /proc/stat))

echo "Total CPU Usage : $CPU_USAGE"

# 3. TOTAL MEMORY USAGE
print_header "TOTAL MEMORY USAGE"
# Parses 'free -m' (in Megabytes) to compute Used, Free, and Percentage
free -m | awk 'NR==2 {
    total=$2; used=$3; free=$4; avail=$7;
    used_pct = (used / total) * 100;
    free_pct = (avail / total) * 100;
    printf "Total Memory    : %d MB\n", total;
    printf "Used Memory     : %d MB (%.2f%%)\n", used, used_pct;
    printf "Available/Free  : %d MB (%.2f%%)\n", avail, free_pct;
}'

# 4. TOTAL DISK USAGE
print_header "TOTAL DISK USAGE"
# Sums all real physical/virtual filesystems (excluding tmpfs, devtmpfs, squashfs)
df -P -B1G -x tmpfs -x devtmpfs -x squashfs -x overlay | awk '
NR>1 {
    total += $2; used += $3; avail += $4;
}
END {
    if (total > 0) {
        used_pct = (used / total) * 100;
        free_pct = (avail / total) * 100;
        printf "Total Disk      : %d GB\n", total;
        printf "Used Disk       : %d GB (%.2f%%)\n", used, used_pct;
        printf "Free Disk       : %d GB (%.2f%%)\n", avail, free_pct;
    }
}'

# 5. TOP 5 PROCESSES BY CPU USAGE
print_header "TOP 5 PROCESSES BY CPU USAGE"
ps -eo pid,user,%cpu,%mem,comm --sort=-%cpu | head -n 6

# 6. TOP 5 PROCESSES BY MEMORY USAGE
print_header "TOP 5 PROCESSES BY MEMORY USAGE"
ps -eo pid,user,%mem,%cpu,comm --sort=-%mem | head -n 6
echo ""

