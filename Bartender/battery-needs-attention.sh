#!/bin/bash
# Prints "true" when either:
#   1. battery is below 30%, or
#   2. battery is charging and below 100%
# Otherwise prints "false". Exit code mirrors the result (0 = true, 1 = false),
# and 2 means no internal battery was found or the output couldn't be parsed.

set -euo pipefail

LOW_THRESHOLD=30

batt_line=$(pmset -g batt | grep 'InternalBattery' || true)
if [[ -z "$batt_line" ]]; then
    echo "error: no internal battery found" >&2
    exit 2
fi

# Example line: " -InternalBattery-0 (id=22806627)	100%; charged; 0:00 remaining present: true"
percent=$(sed -nE 's/.*[[:space:]]([0-9]+)%;.*/\1/p' <<<"$batt_line")
state=$(sed -nE 's/.*[0-9]+%; *([^;]+);.*/\1/p' <<<"$batt_line")

if [[ -z "$percent" || -z "$state" ]]; then
    echo "error: could not parse: $batt_line" >&2
    exit 2
fi

# pmset states: charging, finishing charge, charged, discharging, AC attached.
# Match exactly — "discharging" contains "charging" as a substring.
charging=false
case "$state" in
    "charging" | "finishing charge") charging=true ;;
esac

if (( percent < LOW_THRESHOLD )) || { [[ "$charging" == true ]] && (( percent < 100 )); }; then
    echo true
    exit 0
fi

echo false
exit 1
