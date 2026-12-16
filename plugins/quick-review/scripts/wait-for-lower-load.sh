#!/usr/bin/env bash
set -euo pipefail

SECONDS_BETWEEN_CHECKS=15
SECONDS_BETWEEN_PROGRESS_LINES=600
# Why a random delay, then a fresh check, before returning: several waiting sessions
# see the load drop at the same time; the first to start raises it for the rest.
MAX_RANDOM_START_DELAY_SECONDS=60

cpu_below_percent=70
ram_below_percent=70
below_for_minutes=3
give_up_after_minutes=180

usage() {
  cat <<USAGE
Usage: wait-for-lower-load.sh [--cpu-below PERCENT] [--ram-below PERCENT]
                              [--below-for-minutes N] [--give-up-after-minutes N]

Returns once CPU and RAM have both stayed below the given percentages for
--below-for-minutes, plus a random delay of up to ${MAX_RANDOM_START_DELAY_SECONDS}s.

  --cpu-below PERCENT         1-minute load average over core count (default ${cpu_below_percent})
  --ram-below PERCENT         macOS memory pressure, 100 - "memory free percentage" (default ${ram_below_percent})
  --below-for-minutes N       default ${below_for_minutes}
  --give-up-after-minutes N   default ${give_up_after_minutes}

Exit codes: 0 load is below the limits, 1 gave up, 2 bad usage. Prints the measured load either way.
macOS only.
USAGE
}

require_whole_number() {
  local flag=$1 value=$2
  [[ "$value" =~ ^[0-9]+$ ]] || { echo "$flag needs a whole number, got '$value'" >&2; usage >&2; exit 2; }
}

while (( $# > 0 )); do
  case "$1" in
    --cpu-below|--ram-below|--below-for-minutes|--give-up-after-minutes)
      (( $# >= 2 )) || { echo "$1 needs a value" >&2; usage >&2; exit 2; }
      require_whole_number "$1" "$2"
      case "$1" in
        --cpu-below) cpu_below_percent=$2 ;;
        --ram-below) ram_below_percent=$2 ;;
        --below-for-minutes) below_for_minutes=$2 ;;
        --give-up-after-minutes) give_up_after_minutes=$2 ;;
      esac
      shift 2
      ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [[ "$(uname)" != "Darwin" ]]; then
  echo "wait-for-lower-load.sh only knows how to measure load on macOS, this is $(uname)" >&2
  exit 2
fi

source "$(dirname "$0")/../hooks/lib-machine-load.sh"

limits="CPU below ${cpu_below_percent}% and RAM below ${ram_below_percent}% for ${below_for_minutes} min"
read_machine_load
echo "Waiting for ${limits} (giving up after ${give_up_after_minutes} min). Now: ${MACHINE_LOAD_SUMMARY}"

# Why time is counted in check intervals rather than read from a clock: keeps the
# script testable with a stubbed `sleep`. It leaves out the random start delays
# and the time spent measuring, a few seconds per hour.
load_is_below_limits() {
  read_machine_load
  (( CPU_LOAD_PERCENT < cpu_below_percent && RAM_PRESSURE_PERCENT < ram_below_percent ))
}

waited_seconds=0
below_since_seconds=-1
while true; do
  if load_is_below_limits; then
    (( below_since_seconds >= 0 )) || below_since_seconds=$waited_seconds
    if (( waited_seconds - below_since_seconds >= below_for_minutes * 60 )); then
      sleep $((RANDOM % (MAX_RANDOM_START_DELAY_SECONDS + 1)))
      if load_is_below_limits; then
        echo "Load stayed below the limits after $((waited_seconds / 60)) min. Now: ${MACHINE_LOAD_SUMMARY}"
        exit 0
      fi
      below_since_seconds=-1
    fi
  else
    below_since_seconds=-1
  fi

  if (( waited_seconds >= give_up_after_minutes * 60 )); then
    echo "Gave up after ${give_up_after_minutes} min waiting for ${limits}. Now: ${MACHINE_LOAD_SUMMARY}"
    exit 1
  fi

  if (( waited_seconds > 0 && waited_seconds % SECONDS_BETWEEN_PROGRESS_LINES == 0 )); then
    echo "Still waiting after $((waited_seconds / 60)) min. Now: ${MACHINE_LOAD_SUMMARY}"
  fi

  sleep "$SECONDS_BETWEEN_CHECKS"
  waited_seconds=$((waited_seconds + SECONDS_BETWEEN_CHECKS))
done
