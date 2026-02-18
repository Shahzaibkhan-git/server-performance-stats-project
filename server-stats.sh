#!/usr/bin/env bash
set -u

section() {
    printf "\n==== %s ====\n" "$1"
}

format_kb() {
    awk -v kb="$1" 'BEGIN {
        mib = kb / 1024
        gib = mib / 1024
        if (gib >= 1) printf "%.2f GiB", gib
        else printf "%.0f MiB", mib
    }'
}

read_cpu_fields() {
    awk '/^cpu / {print $2,$3,$4,$5,$6,$7,$8,$9}' /proc/stat
}

cpu_usage_pct() {
    read -r u1 n1 s1 i1 w1 irq1 sirq1 st1 <<< "$(read_cpu_fields)"
    sleep 1
    read -r u2 n2 s2 i2 w2 irq2 sirq2 st2 <<< "$(read_cpu_fields)"

    idle1=$((i1 + w1))
    idle2=$((i2 + w2))
    non_idle1=$((u1 + n1 + s1 + irq1 + sirq1 + st1))
    non_idle2=$((u2 + n2 + s2 + irq2 + sirq2 + st2))
    total1=$((idle1 + non_idle1))
    total2=$((idle2 + non_idle2))

    totald=$((total2 - total1))
    idled=$((idle2 - idle1))

    awk -v totald="$totald" -v idled="$idled" 'BEGIN {
        if (totald <= 0) printf "0.00"
        else printf "%.2f", (totald - idled) * 100 / totald
    }'
}

echo "Server Performance Stats"
echo "Timestamp: $(date '+%Y-%m-%d %H:%M:%S %Z')"
echo "Hostname : $(hostname)"

if [ -r /etc/os-release ]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    echo "OS       : ${PRETTY_NAME:-Unknown}"
fi

echo "Uptime   : $(uptime -p 2>/dev/null || echo 'N/A')"
echo "Load Avg : $(awk '{print $1, $2, $3}' /proc/loadavg)"
echo "Users    : $(who 2>/dev/null | wc -l | tr -d ' ')"

section "CPU"
cpu_pct="$(cpu_usage_pct)"
echo "Total CPU usage: ${cpu_pct}%"

section "Memory"
mem_total_kb="$(awk '/^MemTotal:/ {print $2}' /proc/meminfo)"
mem_avail_kb="$(awk '/^MemAvailable:/ {print $2}' /proc/meminfo)"
mem_used_kb=$((mem_total_kb - mem_avail_kb))
mem_used_pct="$(awk -v u="$mem_used_kb" -v t="$mem_total_kb" 'BEGIN {printf "%.2f", (u*100)/t}')"

echo "Total: $(format_kb "$mem_total_kb")"
echo "Used : $(format_kb "$mem_used_kb") (${mem_used_pct}%)"
echo "Free : $(format_kb "$mem_avail_kb")"

section "Disk"
disk_line="$(df -Pk -x tmpfs -x devtmpfs 2>/dev/null | awk 'NR>1 {u+=$3; a+=$4} END {if (u+a>0) print u, a}')"
if [ -z "$disk_line" ]; then
    disk_line="$(df -Pk / | awk 'NR==2 {print $3, $4}')"
fi
read -r disk_used_kb disk_avail_kb <<< "$disk_line"
disk_total_kb=$((disk_used_kb + disk_avail_kb))
disk_used_pct="$(awk -v u="$disk_used_kb" -v t="$disk_total_kb" 'BEGIN {if (t==0) printf "0.00"; else printf "%.2f", (u*100)/t}')"

echo "Total: $(format_kb "$disk_total_kb")"
echo "Used : $(format_kb "$disk_used_kb") (${disk_used_pct}%)"
echo "Free : $(format_kb "$disk_avail_kb")"

section "Top 5 processes by CPU usage"
ps -eo pid,user,comm,%cpu,%mem --sort=-%cpu | head -n 6

section "Top 5 processes by memory usage"
ps -eo pid,user,comm,%cpu,%mem --sort=-%mem | head -n 6