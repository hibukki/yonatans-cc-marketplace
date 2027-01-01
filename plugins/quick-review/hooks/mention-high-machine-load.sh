#!/usr/bin/env bash
set -euo pipefail

CPU_PERCENT_WORTH_MENTIONING=90
RAM_PERCENT_WORTH_MENTIONING=80

[[ "$(uname)" == "Darwin" ]] || exit 0

source "$(dirname "$0")/lib-common.sh"
source "$(dirname "$0")/lib-machine-load.sh"
require_jq_or_exit

hook_event_name=$(jq -er '.hook_event_name') || { echo "mention-high-machine-load.sh: hook input has no hook_event_name" >&2; exit 1; }

read_machine_load

if (( CPU_LOAD_PERCENT < CPU_PERCENT_WORTH_MENTIONING && RAM_PRESSURE_PERCENT < RAM_PERCENT_WORTH_MENTIONING )); then
  exit 0
fi

add_context_for_claude "$hook_event_name" "High machine load: CPU ${CPU_LOAD_PERCENT}%, RAM ${RAM_PRESSURE_PERCENT}%. Consider using cloud subagents instead. See /quick-review:machine-load"
