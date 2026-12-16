# lib-machine-load.sh - sourced by the agent-launch hook and scripts/wait-for-lower-load.sh
# macOS only: callers check `uname` first.

# Sets CPU_LOAD_PERCENT, RAM_PRESSURE_PERCENT and MACHINE_LOAD_SUMMARY.
#
# CPU: the 1-minute load average over the core count, so it can exceed 100%.
# RAM: 100 minus kern.memorystatus_level, the "System-wide memory free percentage"
# that `memory_pressure` prints. Why not used/total: macOS keeps RAM nearly full
# with cache and compressed pages, so "used" sits near 100% on a healthy machine.
read_machine_load() {
  local load_average_1_minute core_count memory_free_percent
  load_average_1_minute=$(sysctl -n vm.loadavg | awk '{print $2}')
  core_count=$(sysctl -n hw.ncpu)
  memory_free_percent=$(sysctl -n kern.memorystatus_level)

  CPU_LOAD_PERCENT=$(awk -v load="$load_average_1_minute" -v cores="$core_count" 'BEGIN { printf "%d", load / cores * 100 }')
  RAM_PRESSURE_PERCENT=$((100 - memory_free_percent))
  MACHINE_LOAD_SUMMARY="CPU ${CPU_LOAD_PERCENT}% (1-minute load average ${load_average_1_minute} over ${core_count} cores), RAM ${RAM_PRESSURE_PERCENT}% (macOS memory pressure: ${memory_free_percent}% free)"
}
