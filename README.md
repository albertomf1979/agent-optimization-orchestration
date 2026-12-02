# agent-optimization-orchestration

[Español](#español) · [English](#english)

---

## Español

Una skill para **Claude Code** que convierte una sesión larga y secuencial en un **orquestador con
contexto corto y subagentes especializados**, cada uno con su modelo, y con el estado del proyecto
en disco.

> No es un producto oficial de Anthropic. Se basa en la documentación oficial de
> [subagentes](https://code.claude.com/docs/en/sub-agents), [skills](https://code.claude.com/docs/en/skills)
> y [costes](https://code.claude.com/docs/en/costs), consultada el 1/12/2026 con Claude Code 2.1.332.

### La idea

**Opus decide, Sonnet ejecuta, Haiku busca y comprueba. El estado vive en ficheros, no en el chat.**

El ahorro sale de dos cosas: aislar el contexto (lo que lee un subagente no vuelve al hilo
principal) y usar modelos baratos para el trabajo mecánico. Los agentes por sí solos gastan **más**
tokens: esta configuración solo ahorra si los subagentes devuelven resúmenes cortos y el plan y el
progreso viven en disco.

### Qué hace

Con `/agent-optimization-orchestration` en un proyecto:

1. **Detecta el modo:** proyecto nuevo o en curso.
2. **Diagnostica:** tamaño de los CLAUDE.md, subagentes y sus modelos, el Explore integrado,
   `CLAUDE_CODE_SUBAGENT_MODEL` y `CLAUDE_CODE_SUBAGENT_MODEL_FORCE`, servidores MCP y estado en
   disco. Cierra con las tres mejoras de mayor impacto.
3. **Propone** los ficheros que va a crear, separando los de usuario (afectan a todos tus
   proyectos) de los de proyecto, y **no escribe nada sin tu confirmación**.
4. **Aplica:**

   | Fichero | Qué es |
   | --- | --- |
   | `~/.claude/agents/Explore.md` | Explore en Haiku, de solo lectura y sin CLAUDE.md |
   | `.claude/agents/implementer.md` | Implementa una tarea del plan (Sonnet) |
   | `.claude/agents/reviewer.md` | Revisa el diff sin tocar nada (Sonnet) |
   | `.claude/agents/test-runner.md` | Pasa pruebas, lint y compilación (Haiku) |
   | `.claude/settings.json` | `CLAUDE_CODE_SUBAGENT_MODEL=sonnet` como respaldo (se fusiona) |
   | `docs/plan.md`, `docs/progress.md` | Plan, con el Tipo de cada tarea, y registro de progreso |
   | `CLAUDE.md` | Una sección breve de «Modo de trabajo» |
   | `.claude/commands/siguiente-tarea.md`, `tarea-rapida.md` | Los comandos del día a día |

5. **Verifica** el frontmatter y te dice cómo comprobar que el enrutado de modelos funciona.

Nunca sobrescribe un agente que ya tengas, fusiona los JSON de settings en vez de reemplazarlos y
no desactiva servidores MCP: solo recomienda cuáles quitar.

### El día a día: `/siguiente-tarea`

Toma la siguiente tarea pendiente de `docs/plan.md`, la delega en `implementer`, pasa
`test-runner` y `reviewer` (con dos vueltas de corrección como máximo), actualiza
`docs/progress.md` y **te propone el commit sin hacerlo**. Una tarea por invocación.

### Cuándo no orquestar: `/tarea-rapida`

Orquestar tiene un coste fijo: el hilo de Opus y el arranque en frío de cada subagente. Para una
tarea pequeña y ya decidida sale más caro que hacerla directamente con Sonnet. Por eso cada tarea
del plan lleva un **Tipo**, que se decide una sola vez al crear el plan:

- **rápida:** está decidida, se sabe dónde tocar, afecta a unos 3 ficheros como máximo y se
  verifica con un test o un comando. Por ejemplo, un bug ya localizado, un renombrado o un ajuste
  de texto. Se hace con `/tarea-rapida N`: Sonnet, sin subagentes.
- **orquestada:** todo lo demás. Va por `/siguiente-tarea`.

Si `/siguiente-tarea` llega a una tarea rápida, no la orquesta: te pide `/clear` y
`/tarea-rapida N`. El `/clear` evita que Sonnet tenga que releer sin caché el contexto que acumuló
Opus. Si `/tarea-rapida` descubre que la tarea no era tan sencilla, la reclasifica como orquestada
y te remite a `/siguiente-tarea`.

### Instalación

Requisitos: Claude Code 2.1.271 o posterior (`omitClaudeMd`; el orden de resolución de modelos
actual es de la 2.1.251).

```bash
git clone https://github.com/albertomf1979/agent-optimization-orchestration.git
cd agent-optimization-orchestration
./install.sh            # versión en español
./install.sh --lang en  # versión en inglés
```

`install.sh` enlaza la carpeta del idioma en `~/.claude/skills/agent-optimization-orchestration`.
Con `--copy` copia en vez de enlazar; con `--uninstall` retira el enlace. Instala solo un idioma:
las dos versiones comparten nombre.

### Uso

```text
/agent-optimization-orchestration            detecta el modo solo
/agent-optimization-orchestration nuevo      proyecto nuevo
/agent-optimization-orchestration en-curso   proyecto en curso
```

La skill solo se lanza con el comando (`disable-model-invocation: true`): toca configuración de
usuario, y así su descripción no ocupa contexto en cada sesión.

### Estructura

```text
es/                       versión en español (en/ es idéntica, en inglés)
  SKILL.md                el flujo que sigue Claude Code
  templates/
    agents/               Explore, implementer, reviewer, test-runner
    commands/             siguiente-tarea.md, tarea-rapida.md (en/: next-task.md, quick-task.md)
    docs/                 plan.md, progress.md
    claude-md-section.md  la sección para CLAUDE.md
    settings-env.json     el modelo de respaldo de los subagentes
install.sh
```

### Vigencia y limitaciones

- Los subagentes de Claude Code cambian deprisa. Si el enrutado no se aplica, revisa la versión:
  antes de la 2.1.251, `CLAUDE_CODE_SUBAGENT_MODEL` tenía prioridad sobre el `model` de cada
  agente.
- `CLAUDE_CODE_SUBAGENT_MODEL_FORCE=1` anula el `model` de todos los agentes; la skill lo detecta,
  pero no lo cambia.
- Los agent teams multiplican el consumo (~7x cuando los compañeros trabajan en modo plan). La
  skill no los usa.
- La estimación de tokens es aproximada (4 caracteres por token).

### Licencia

MIT. © 2026 Alberto Martín Fernández.

---

## English

A **Claude Code** skill that turns one long, sequential session into a **short-context
orchestrator with specialised subagents**, each on its own model, with the project state kept on
disk.

> Not an official Anthropic product. Based on the official documentation on
> [subagents](https://code.claude.com/docs/en/sub-agents), [skills](https://code.claude.com/docs/en/skills)
> and [costs](https://code.claude.com/docs/en/costs), as of 1 December 2026 (Claude Code 2.1.332).

### The idea

**Opus decides, Sonnet executes, Haiku searches and checks. State lives in files, not in the
chat.**

The savings come from two things: isolating context (what a subagent reads never returns to the
main thread) and using cheap models for mechanical work. Agents on their own spend **more** tokens:
this setup only saves if subagents return short summaries and the plan and progress live on disk.

### What it does

Run `/agent-optimization-orchestration` in a project:

1. **Detects the mode:** new or ongoing project.
2. **Diagnoses:** CLAUDE.md size, subagents and their models, the built-in Explore,
   `CLAUDE_CODE_SUBAGENT_MODEL` and `CLAUDE_CODE_SUBAGENT_MODEL_FORCE`, MCP servers and state on
   disk. It closes with the three highest-impact improvements.
3. **Proposes** the files it will create, separating user-level ones (they affect all your
   projects) from project-level ones, and **writes nothing without your confirmation**.
4. **Applies:**

   | File | What it is |
   | --- | --- |
   | `~/.claude/agents/Explore.md` | Explore on Haiku, read-only and without CLAUDE.md |
   | `.claude/agents/implementer.md` | Implements one task from the plan (Sonnet) |
   | `.claude/agents/reviewer.md` | Reviews the diff without touching anything (Sonnet) |
   | `.claude/agents/test-runner.md` | Runs tests, lint and build (Haiku) |
   | `.claude/settings.json` | `CLAUDE_CODE_SUBAGENT_MODEL=sonnet` as fallback (merged) |
   | `docs/plan.md`, `docs/progress.md` | Plan, with each task's Type, and progress log |
   | `CLAUDE.md` | A short "Way of working" section |
   | `.claude/commands/next-task.md`, `quick-task.md` | The day-to-day commands |

5. **Verifies** the frontmatter and tells you how to check that model routing works.

It never overwrites an agent you already have, merges settings JSON instead of replacing it and
does not disable MCP servers: it only recommends which ones to remove.

### Day to day: `/next-task`

Takes the next pending task from `docs/plan.md`, delegates it to `implementer`, runs
`test-runner` and `reviewer` (two correction rounds at most), updates `docs/progress.md` and
**proposes the commit without making it**. One task per invocation.

### When not to orchestrate: `/quick-task`

Orchestrating has a fixed cost: the Opus thread and the cold start of every subagent. For a small,
already decided task it costs more than doing it directly with Sonnet. That is why every task in
the plan has a **Type**, decided once when the plan is created:

- **quick:** it is decided, you know where to change things, it touches about 3 files at most and
  a test or a command verifies it. For example, a bug already located, a rename or a text tweak.
  It is done with `/quick-task N`: Sonnet, no subagents.
- **orchestrated:** everything else. It goes through `/next-task`.

If `/next-task` reaches a quick task, it does not orchestrate it: it asks you to run `/clear` and
`/quick-task N`. The `/clear` saves Sonnet from re-reading, uncached, the context Opus built up.
If `/quick-task` finds the task was not that simple, it reclassifies it as orchestrated and sends
you to `/next-task`.

### Installation

Requirements: Claude Code 2.1.271 or later (`omitClaudeMd`; the current model resolution order
dates from 2.1.251).

```bash
git clone https://github.com/albertomf1979/agent-optimization-orchestration.git
cd agent-optimization-orchestration
./install.sh --lang en  # English version
./install.sh            # Spanish version
```

`install.sh` links the language folder into `~/.claude/skills/agent-optimization-orchestration`.
`--copy` copies instead of linking; `--uninstall` removes the link. Install only one language:
both versions share the same name.

### Usage

```text
/agent-optimization-orchestration               detects the mode itself
/agent-optimization-orchestration new           new project
/agent-optimization-orchestration in-progress   ongoing project
```

The skill only runs from the command (`disable-model-invocation: true`): it touches user-level
configuration, and this way its description takes no context in every session.

### Layout

```text
en/                       English version (es/ is identical, in Spanish)
  SKILL.md                the workflow Claude Code follows
  templates/
    agents/               Explore, implementer, reviewer, test-runner
    commands/             next-task.md, quick-task.md (es/: siguiente-tarea.md, tarea-rapida.md)
    docs/                 plan.md, progress.md
    claude-md-section.md  the CLAUDE.md section
    settings-env.json     the subagents' fallback model
install.sh
```

### Currency and limitations

- Claude Code subagents change fast. If routing is not applied, check the version: before 2.1.251,
  `CLAUDE_CODE_SUBAGENT_MODEL` took priority over each agent's `model`.
- `CLAUDE_CODE_SUBAGENT_MODEL_FORCE=1` overrides every agent's `model`; the skill detects it but
  does not change it.
- Agent teams multiply consumption (~7x when teammates run in plan mode). The skill does not use
  them.
- The token estimate is approximate (4 characters per token).

### License

MIT. © 2026 Alberto Martín Fernández.
