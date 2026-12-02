---
name: agent-optimization-orchestration
description: Use when you want a Claude Code project to spend fewer tokens by moving from one long sequential session to a short-context orchestrator with specialised subagents, each on its own model, and with the plan and progress kept on disk. For new or ongoing projects.
argument-hint: "[new|in-progress]"
disable-model-invocation: true
---

# Agent Optimization & Orchestration

**Goal:** move from one long, sequential session ("waterfall") to an orchestrator with a short context and specialised subagents, each on its own model.

The savings come from two things: isolating context (what a subagent reads never returns to the main thread) and using cheap models for mechanical work. Agents on their own spend MORE tokens: this setup only saves if the short-summary and state-on-disk rules are respected.

**Principle:** Opus decides, Sonnet executes, Haiku searches and checks. State lives in files, not in the chat.

Always respond in English.

The templates are in `${CLAUDE_SKILL_DIR}/templates/`. Read each one only when you are about to write the matching file.

## Decision rule: when NOT to orchestrate

Orchestrating has a fixed cost: the Opus thread and the cold start of every subagent. For a small, already decided task it costs more than doing it directly with Sonnet.

A task is **quick** if it meets all four conditions:

- **(a) It is decided:** no design or architecture decisions are pending.
- **(b) It is located:** you know where to change things without exploring the code.
- **(c) It is small:** it touches about 3 files at most.
- **(d) It is verifiable:** a test, a command or a concrete check confirms it.

Examples: a bug already located, a rename, an already specified script, a text or style tweak.

Quick task → `/quick-task`. If any condition fails, the task is **orchestrated** → `/next-task`.

Classification happens once, when the plan is created (step 3.4), so Opus is not paid to reclassify on every run. It only changes if `/quick-task` finds that the task does not meet the rule: it then marks it as orchestrated.

## 0. Detect the mode

If the user passed an argument (`$ARGUMENTS` = `new` or `in-progress`), use it. Otherwise, check:

- Is there code or git history? (`git log --oneline | head -20`, `ls`)
- Do `.claude/agents/`, `docs/plan.md`, `docs/progress.md`, `CLAUDE.md` exist?

Empty or nearly empty repository → **Mode A: new project**. Code, history or previous configuration → **Mode B: ongoing project**.

State in one line which mode you detected.

## 1. Diagnosis (both modes)

Present a short table with:

- **CLAUDE.md:** size of every file that gets loaded: `~/.claude/CLAUDE.md`, `CLAUDE.md` (or `.claude/CLAUDE.md`), `CLAUDE.local.md` and any files they import with `@` (`wc -c`; tokens ≈ characters / 4). More than ~2,500 tokens in total: candidate for trimming. Every subagent loads them again, so they are paid once per delegation.
- **Existing subagents** in `~/.claude/agents/` and `.claude/agents/`: `name`, `model` and `description` length. Flag as RISK those using `model: inherit` (they always inherit the session model, usually Opus) and those without `model` when `CLAUDE_CODE_SUBAGENT_MODEL` is not set (then they inherit too).
- **Explore override:** does `~/.claude/agents/Explore.md` or `.claude/agents/Explore.md` exist with `model: haiku`? If not, Explore runs on the session model (usually Opus).
- **Default subagent model:** look for `CLAUDE_CODE_SUBAGENT_MODEL` in `~/.claude/settings.json`, `.claude/settings.json`, `.claude/settings.local.json` and the environment.
- **Routing blockers:** look in the same places for `CLAUDE_CODE_SUBAGENT_MODEL_FORCE`. If it is `1`, every agent's `model` is ignored and routing does not apply. Also flag an `availableModels` list that excludes `haiku` or `sonnet`.
- **MCP servers:** `claude mcp list` and `.mcp.json`. Point out the ones this project probably does not use. With tool search, on by default, only their names and instructions enter the context, not the full definitions: they weigh less than they used to, but not zero. `/context` gives the real figure.
- **State on disk:** is there a plan and a progress log outside the chat?

Close the diagnosis with the 3 highest-impact improvements for THIS project, in order.

## 2. Proposal and confirmation

List the files you will create or modify, split into:

- **User level** (`~/.claude/...`): affects ALL projects. Ask for explicit confirmation.
- **Project level** (`.claude/...`, `docs/...`, `CLAUDE.md`).

Do not write anything until the user confirms. Rules:

- Never overwrite an existing agent. If it lacks `model`, propose adding it and show the diff.
- Settings JSON files are merged, never replaced.
- MCP servers are not disabled automatically: only recommend which ones to remove.

## 3. Apply

| Step | Destination | Template |
| --- | --- | --- |
| 3.1 Explore on Haiku (only if it does not exist) | `~/.claude/agents/Explore.md` | `templates/agents/Explore.md` |
| 3.2 Specialists | `.claude/agents/implementer.md`, `reviewer.md`, `test-runner.md` | `templates/agents/` |
| 3.3 Fallback model | merge into `.claude/settings.json` | `templates/settings-env.json` |
| 3.4 State on disk | `docs/plan.md`, `docs/progress.md` | `templates/docs/` |
| 3.5 Way of working | add a section to `CLAUDE.md` | `templates/claude-md-section.md` |
| 3.6 Daily commands | `.claude/commands/next-task.md`, `quick-task.md` | `templates/commands/` |

Notes per step:

- **3.1:** the template sets `omitClaudeMd: true`. The built-in Explore does not load CLAUDE.md; the replacement must not load it either, or it eats part of the savings.
- **3.2:** adapt `tools` and the test commands to the detected stack (`package.json`, `pyproject.toml`, `wrangler.toml`, `netlify.toml`…). Replace the `{{…}}` placeholders in the templates; if a command does not apply, delete its line.
- **3.3:** if the user prefers it global, merge into `~/.claude/settings.json`; if they want it for themselves only and not for the rest of the team, into `.claude/settings.local.json`.
- **3.4 Mode A:** build the plan with numbered tasks from what the user tells you (ask for the goal if they have not said it). Each task: title, scope in one sentence, definition of done and Type.
- **3.4 Mode B:** rebuild the plan from the real state: recent `git log`, `grep -rn "TODO\|FIXME"`, open issues if `gh` is available, and what the user says. Mark as done what is already done. Ask the user to validate the plan before continuing.
- **3.4 (both modes):** classify every pending task as `quick` or `orchestrated` according to the decision rule and record it in the Type column. This is the only time tasks are classified.
- **3.5:** if CLAUDE.md exceeds ~2,500 tokens, propose moving the reference sections (detailed conventions, API documentation) to `docs/` and leaving only a link to each in CLAUDE.md. Add the section without expanding it: it is loaded on every turn and in every subagent.

## 4. Verification and wrap-up

- Re-read every file you created and check that its YAML frontmatter is valid.
- If `~/.claude/agents/` or `.claude/agents/` did not exist before, warn that Claude Code may need a restart to load the new agents.
- Tell the user how to check it:
  - `/agents` to see the loaded agents and their models.
  - `/context` at the start of the next session, to compare with the diagnosis.
  - During the first session with `/next-task`, check usage per model: `/tasks` shows each running subagent's model. If Opus still takes almost everything, routing is not being applied. Check, in this order: `CLAUDE_CODE_SUBAGENT_MODEL_FORCE`, the `availableModels` list, the Claude Code version (before 2.1.251 the environment variable came first) and the current priority order: per-invocation override > frontmatter `model` > `CLAUDE_CODE_SUBAGENT_MODEL` > session model.
  - A/B test, measuring each session with `/usage`: compare a task done the old way (one long session) with a similar one done with `/next-task`. Also compare a quick task done with `/quick-task` against a similar one done with `/next-task`. If `/quick-task` does not come out cheaper, review the decision rule.
- Remind the user that agent teams multiply consumption (~7x when teammates run in plan mode). Use them only for truly independent parallel work.

Close with a summary: files created or modified, the 3 improvements applied and the most relevant pending improvement (usually, disabling unused MCP servers).
