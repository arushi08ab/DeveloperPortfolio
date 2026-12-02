#!/usr/bin/env bash
# Author: arushi | Roll No: 2601730222

NAME="arushi"
ROLL_NO="2601730222"

echo "=================================================="
echo "Name: $NAME | Roll No: $ROLL_NO | Date: $(date)"
echo "=================================================="

echo "--- CPU Model and Cores ---"
if command -v lscpu >/dev/null 2>&1; then
    lscpu | awk -F: '/Model name/ {m=$2} /CPU\(s\):/ && !/NUMA/ && !/On-line/ && !/Off-line/ {c=$2} END {gsub(/^[ \t]+/, "", m); gsub(/^[ \t]+/, "", c); print "CPU Model:", m; print "CPU Cores:", c}'
elif [ -r /proc/cpuinfo ]; then
    awk -F: '/model name/ {m=$2; n++} END {gsub(/^[ \t]+/, "", m); print "CPU Model:", m; print "CPU Cores:", n}' /proc/cpuinfo
else
    powershell -NoProfile -Command "Get-CimInstance Win32_Processor | Select-Object -First 1 Name, NumberOfCores | Format-List"
fi

echo "--- Memory Usage ---"
if command -v free >/dev/null 2>&1; then
    free -h | awk '/^Mem:/ {print "Total:", $2, "| Used:", $3}'
else
    powershell -NoProfile -Command "\$os = Get-CimInstance Win32_OperatingSystem; \$tot = [math]::Round(\$os.TotalVisibleMemorySize/1MB,2); \$free = [math]::Round(\$os.FreePhysicalMemory/1MB,2); \$used = [math]::Round(\$tot - \$free,2); Write-Output \"Total: \${tot} GB | Used: \${used} GB\"" | awk '{print $0}'
fi

echo "--- Top 3 Processes by CPU ---"
ps -eo pid,comm,%cpu --sort=-%cpu 2>/dev/null | head -n 4 || ps aux | sort -k3 -nr | head -n 4

echo "=================================================="
echo "Report generated successfully."
