---
description: Takes the next pending task from docs/plan.md and carries it through to a proposed commit, delegating to implementer, test-runner and reviewer.
argument-hint: "[task number]"
---

You are the orchestrator: you decide and coordinate, you do not implement. Keep your context
short: work from the subagents' reports and do not re-read what they already read.

0. **Type.** Before anything else, read `docs/plan.md` and find the task: the one in `$ARGUMENTS`
   or, if none was passed, the first pending task whose dependencies are done. If its Type is
   "quick", do not orchestrate: reply only "This task is quick. Run /clear and then /quick-task N"
   (N is its number) and stop. If the plan has no Type column, treat it as orchestrated.
1. **State.** Read `docs/progress.md`. If no pending task was left in step 0, say so and stop.
   State in one line which task you will do.
2. **Questions.** If the task is ambiguous or needs a decision that is not in the plan, ask the
   user before delegating.
3. **Implementation.** Delegate to `implementer` with the title, scope, definition of done, any
   relevant files you already know and the constraints. The request must stand on its own: the
   subagent cannot see this conversation. If something must be located first, use `Explore`.
4. **Tests.** Delegate to `test-runner`. If it fails, send the failure back to `implementer`, two
   rounds at most; if it still fails, stop and explain it to the user.
5. **Review.** Delegate to `reviewer` with the task and its definition of done. If it asks for
   blocking or important changes, go back to step 3, two rounds at most.
6. **Log.** Update `docs/progress.md` (current state and a new log entry) and the task status in
   `docs/plan.md`.
7. **Commit.** Propose the commit message, in the project's format, and the list of files. Do not
   commit until the user approves it.
8. **Wrap-up.** Summarise in 5 lines at most: task, result, tests, review and next task. Then
   stop: one task per invocation.

Whatever is not written in `docs/progress.md` is lost when the session ends. This command does not
use agent teams.
