---
name: machine-load
description: Use when the machine load is high (a hook mentions it), before starting several subagents or heavy commands, or when the user asks what's using their Mac's CPU or RAM. Shows the load, the programs using the most CPU and RAM, and how to wait for lower load.
allowed-tools: Bash("${CLAUDE_PLUGIN_ROOT}/scripts/machine-load.sh"), Bash("${CLAUDE_PLUGIN_ROOT}/scripts/wait-for-lower-load.sh" --help)
---

## Load now

!`"${CLAUDE_PLUGIN_ROOT}/scripts/machine-load.sh"`

## Waiting for lower load

`"${CLAUDE_PLUGIN_ROOT}/scripts/wait-for-lower-load.sh"` waits until the load drops. As a background Bash command it costs nothing while waiting:

!`"${CLAUDE_PLUGIN_ROOT}/scripts/wait-for-lower-load.sh" --help`

Whether to wait, start fewer subagents, or go ahead depends on how urgent the task is and on what the user asked for. A program you started that's using a lot (e.g. a stuck process) might be worth mentioning to the user.
