#!/usr/bin/env bash
# Prints the machine load and the processes using the most CPU and RAM. macOS only.
set -euo pipefail

source "$(dirname "$0")/../hooks/lib-machine-load.sh"
read_machine_load
echo "$MACHINE_LOAD_SUMMARY"

# Grouped by program name, so e.g. many `claude` processes show as one total.
print_top_programs() {
  local sort_column=$1
  ps -Ao pcpu=,rss=,comm= | awk '{
    cpu = $1; mb = $2 / 1024
    sub(/^ *[^ ]+ +[^ ]+ +/, ""); sub(/.*\//, "")
    total_cpu[$0] += cpu; total_mb[$0] += mb; count[$0]++
  } END {
    for (name in count) printf "%.0f\t%.0f\t%d\t%s\n", total_cpu[name], total_mb[name], count[name], name
  }' | sort -t $'\t' -k"$sort_column" -nr | awk -F '\t' 'NR <= 8 {
    printf "  %5d%% CPU  %6d MB  %3d x %s\n", $1, $2, $3, $4
  }'
}

echo
echo "Top programs by CPU:"
print_top_programs 1
echo
echo "Top programs by RAM:"
print_top_programs 2
