---
name: fix
description: Small correction outside the task flow.
argument-hint: "[what is wrong]"
disable-model-invocation: true
model: opus
---

# /fix

1. If the problem is not clear, ask what happens, what should happen and where.
2. Find the cause. For a broad search, delegate to `explorer`; do not scan the repository here.
3. Say what you found and what you intend to change. Wait for confirmation.
4. Make the **smallest** change. No refactoring along the way.
5. Invoke the `verify` skill. Show the result, not the log.
6. If the fix revealed a flaw in the spec or the architecture, record it in `.spec/state.md`
   under "blockers". `/close` decides what to do with it.
