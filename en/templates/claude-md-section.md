## Way of working

This session is the orchestrator: it decides and coordinates; mechanical work is delegated.
Opus decides, Sonnet executes, Haiku searches and checks.

- Search or locate code → `Explore` (Haiku).
- Implement a task from the plan → `implementer` (Sonnet).
- Tests, lint or build → `test-runner` (Haiku).
- Review a change before the commit → `reviewer` (Sonnet).
- Subagents return summaries of 10 lines at most. Do not re-read in the main thread what a
  subagent already read.
- State lives in files: `docs/plan.md` (what to do) and `docs/progress.md` (what is done and what
  is left). They are updated when each task closes; the chat history does not count.
- To move forward: `/next-task`.
- Quick tasks (decided, located, ≤3 files, verifiable): `/quick-task` with Sonnet, no
  subagents.
- Agent teams only for truly independent parallel work: they multiply consumption.
