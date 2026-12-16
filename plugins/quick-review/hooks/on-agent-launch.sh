#!/usr/bin/env bash
set -euo pipefail

CPU_PERCENT_WORTH_MENTIONING=90
RAM_PERCENT_WORTH_MENTIONING=80

[[ "$(uname)" == "Darwin" ]] || exit 0

source "$(dirname "$0")/lib-common.sh"
source "$(dirname "$0")/lib-machine-load.sh"
require_jq_or_exit

read_machine_load

if (( CPU_LOAD_PERCENT < CPU_PERCENT_WORTH_MENTIONING && RAM_PRESSURE_PERCENT < RAM_PERCENT_WORTH_MENTIONING )); then
  exit 0
fi

wait_script="$CLAUDE_PLUGIN_ROOT/scripts/wait-for-lower-load.sh"

pre_tool_context "Machine load when this launch started: ${MACHINE_LOAD_SUMMARY}.
The launch was not blocked. \`bash $wait_script\` waits until CPU and RAM stay below given percentages (see --help for the limits and defaults), then exits 0, or exits 1 when it gives up. As a background Bash command it costs nothing while waiting. Whether waiting fits depends on how urgent this task is and on what the user asked for."
