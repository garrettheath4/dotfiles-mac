#!/usr/bin/env bash
# vim: set nobackup:
#
# Bartender trigger script companion to topProc.8s.sh.
# Prints `true` when the process using the most CPU is at or above the threshold
# (default 80%), otherwise prints `false`. Bartender treats `1`, `yes`, or `true`
# as a positive trigger result.
#
# Override the threshold with the VAR_CPU_PERCENT_THRESHOLD environment variable.

threshold="${VAR_CPU_PERCENT_THRESHOLD:-80}"

# ps -A -r: all processes, sorted by CPU (highest first); %cpu= suppresses the header
topCpuPercent="$(ps -A -r -o %cpu= | head -n1)"

# Use awk for the comparison since %cpu is a decimal (e.g. 83.4)
awk -v cpu="$topCpuPercent" -v t="$threshold" 'BEGIN { print ((cpu + 0 >= t + 0) ? "true" : "false") }'
