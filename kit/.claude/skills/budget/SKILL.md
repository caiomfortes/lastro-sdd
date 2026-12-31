---
name: budget
description: Measures the project's fixed context cost and points out what to cut. Use when sessions get expensive or slow.
user-invocable: false
model: inherit
allowed-tools: Read, Glob, Grep, Bash(./scripts/ctx-budget.sh *), Bash(wc *)
---

# /budget

**Read only.** You measure and propose; you change nothing without the user's order.

Run it when sessions start to get expensive or slow.

## 1. Measure the fixed prefix

```
./scripts/ctx-budget.sh
```

It adds up what is loaded in every session: AGENTS.md, CLAUDE.md, state.md and imports.

Below 5k tokens is healthy. Above 15k, something grew that should not have.

## 2. Measure the MCP servers

Current versions of Claude Code load only the names of the tools until they are used, so an idle server costs little. See the real
cost in `/context`, and disconnect what is no longer used. For GitHub, prefer the `gh` CLI.

What usually weighs most is a long conversation. `/usage` shows the consumption per skill, subagent and MCP server: ask the user to run
it, because only they can.

## 3. Look for growth

```
wc -l .spec/*.md .spec/features/*/*.md AGENTS.md CLAUDE.md | sort -n | tail -15
```

Look for automatically loaded files that grew: `state.md` above 40 lines, `board.md` with finished tasks, a feature above 200
lines. They indicate that `/close` is not pruning.

## 4. Report

One table: item, estimated cost, verdict (keep / prune / move to archive / disconnect).
Propose the cuts. Do not execute without approval.
