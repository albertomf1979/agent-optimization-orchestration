---
description: Runs a small, already decided task with Sonnet, without orchestrating
model: sonnet
argument-hint: "<task or plan task number>"
---

The task is: $ARGUMENTS. If it is a number, read it in `docs/plan.md`.

Do it directly, without subagents:

1. Read only the files you strictly need.
2. Make the change.
3. Run the affected tests.
4. If the task comes from the plan, mark it as `done` in `docs/plan.md`. If `docs/progress.md`
   exists, add an entry to the log.
5. Do not commit: propose the message and wait for the user to approve it.
6. Summarise in 5 lines at most: what you changed, the test result and the proposed commit.

If while working you find that the task does not meet the rule (the code needs exploring or
something needs deciding), stop. If it comes from the plan, change its Type to `orchestrated` in
`docs/plan.md`, so `/next-task` does not send it back here. Then recommend `/next-task` instead of
carrying on.
