---
name: machine-load
description: Use when the machine load is high (a hook mentions it), before starting several subagents or heavy commands, or when the user asks what's using their Mac's CPU or RAM. Shows the load, the programs using the most CPU and RAM, how to wait for lower load, and how to use cloud subagents instead.
allowed-tools: Bash("${CLAUDE_PLUGIN_ROOT}/scripts/machine-load.sh"), Bash("${CLAUDE_PLUGIN_ROOT}/scripts/wait-for-lower-load.sh" --help)
---

## Load now

!`"${CLAUDE_PLUGIN_ROOT}/scripts/machine-load.sh"`

## Cloud subagents

The Agent tool's `isolation: "remote"`, where available, runs the subagent on a cloud VM instead of this Mac. There's no separate charge for the VM, and model usage counts toward the plan's limits as usual.

It works on its own clone of the repo, so push the commits it needs first. Work that needs this machine (uncommitted changes, local files or apps) should stay on the Mac. But consider talking to the user about solving that problem, to support cloud agents in more cases.

Docs: [cloud sessions](https://code.claude.com/docs/en/claude-code-on-the-web), [cloud environments](https://code.claude.com/docs/en/cloud-environments) (setup scripts, environment variables, network access).

## Waiting for lower load

`"${CLAUDE_PLUGIN_ROOT}/scripts/wait-for-lower-load.sh"` waits until the load drops. As a background Bash command it costs nothing while waiting:

!`"${CLAUDE_PLUGIN_ROOT}/scripts/wait-for-lower-load.sh" --help`

Whether to use the cloud, wait, start fewer subagents, or go ahead depends on how urgent the task is and on what the user asked for. A program you started that's using a lot (e.g. a stuck process) might be worth mentioning to the user.
