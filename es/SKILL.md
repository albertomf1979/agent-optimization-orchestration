---
name: agent-optimization-orchestration
description: Úsala cuando quieras que un proyecto de Claude Code gaste menos tokens pasando de una sesión larga y secuencial a un orquestador con contexto corto y subagentes especializados, cada uno con su modelo, y con el plan y el progreso en disco. Para proyectos nuevos o en curso.
argument-hint: "[nuevo|en-curso]"
disable-model-invocation: true
---

# Agent Optimization & Orchestration

**Objetivo:** pasar de una sesión larga y secuencial («cascada») a un orquestador con contexto corto y subagentes especializados, cada uno con su modelo.

El ahorro sale de dos cosas: aislar el contexto (lo que lee un subagente no vuelve al hilo principal) y usar modelos baratos para el trabajo mecánico. Los agentes por sí solos gastan MÁS tokens: esta configuración solo ahorra si se respetan las reglas de resumen corto y de estado en disco.

**Principio:** Opus decide, Sonnet ejecuta, Haiku busca y comprueba. El estado vive en ficheros, no en el chat.

Responde siempre en español.

Las plantillas están en `${CLAUDE_SKILL_DIR}/templates/`. Léelas solo cuando vayas a escribir el fichero correspondiente.

## Regla de decisión: cuándo NO orquestar

Orquestar tiene un coste fijo: el hilo de Opus y el arranque en frío de cada subagente. En una tarea pequeña y ya decidida cuesta más que hacerla directamente con Sonnet.

Una tarea es **rápida** si cumple las cuatro condiciones:

- **(a) Está decidida:** no quedan decisiones de diseño ni de arquitectura pendientes.
- **(b) Está localizada:** se sabe dónde tocar sin explorar el código.
- **(c) Es pequeña:** afecta a unos 3 ficheros como máximo.
- **(d) Es verificable:** se comprueba con un test, un comando o una comprobación concreta.

Ejemplos: un bug ya localizado, un renombrado, un script ya especificado, un ajuste de texto o de estilo.

Tarea rápida → `/tarea-rapida`. Si falla alguna condición, la tarea es **orquestada** → `/siguiente-tarea`.

La clasificación se hace una sola vez, al crear el plan (paso 3.4), para no pagar a Opus por reclasificar en cada ejecución. Solo cambia si `/tarea-rapida` descubre que la tarea no cumple la regla: entonces la marca como orquestada.

## 0. Detectar el modo

Si el usuario ha pasado argumento (`$ARGUMENTS` = `nuevo` o `en-curso`), úsalo. Si no, compruébalo:

- ¿Hay código o historial git? (`git log --oneline | head -20`, `ls`)
- ¿Existen `.claude/agents/`, `docs/plan.md`, `docs/progress.md`, `CLAUDE.md`?

Repositorio vacío o casi vacío → **Modo A: proyecto nuevo**. Hay código, historial o configuración previa → **Modo B: proyecto en curso**.

Di en una línea qué modo has detectado.

## 1. Diagnóstico (ambos modos)

Presenta una tabla breve con:

- **CLAUDE.md:** tamaño de todos los que se cargan: `~/.claude/CLAUDE.md`, `CLAUDE.md` (o `.claude/CLAUDE.md`), `CLAUDE.local.md` y los ficheros que importen con `@` (`wc -c`; tokens ≈ caracteres / 4). Más de ~2.500 tokens en total: candidato a recorte. Cada subagente vuelve a cargarlos, así que pesan una vez por delegación.
- **Subagentes existentes** en `~/.claude/agents/` y `.claude/agents/`: `name`, `model` y longitud de `description`. Marca como RIESGO los que usen `model: inherit` (siempre heredan el modelo de la sesión, normalmente Opus) y los que no tengan `model` cuando no exista `CLAUDE_CODE_SUBAGENT_MODEL` (entonces también heredan).
- **Override de Explore:** ¿existe `~/.claude/agents/Explore.md` o `.claude/agents/Explore.md` con `model: haiku`? Si no, Explore corre en el modelo de la sesión (normalmente Opus).
- **Modelo por defecto de subagentes:** busca `CLAUDE_CODE_SUBAGENT_MODEL` en `~/.claude/settings.json`, `.claude/settings.json`, `.claude/settings.local.json` y el entorno.
- **Bloqueos del enrutado:** busca en los mismos sitios `CLAUDE_CODE_SUBAGENT_MODEL_FORCE`. Si vale `1`, se ignora el `model` de todos los agentes y el enrutado no se aplica. Señala también una lista `availableModels` que excluya `haiku` o `sonnet`.
- **Servidores MCP:** `claude mcp list` y `.mcp.json`. Señala los que probablemente no use este proyecto. Con la búsqueda de herramientas, activa por defecto, solo entran en contexto sus nombres y sus instrucciones, no las definiciones completas: pesan menos que antes, pero no cero. `/context` da la cifra real.
- **Estado en disco:** ¿hay plan y registro de progreso fuera del chat?

Cierra el diagnóstico con las 3 mejoras de mayor impacto para ESTE proyecto, ordenadas.

## 2. Propuesta y confirmación

Enumera qué ficheros vas a crear o modificar, separando:

- **Nivel usuario** (`~/.claude/...`): afecta a TODOS los proyectos. Pide confirmación explícita.
- **Nivel proyecto** (`.claude/...`, `docs/...`, `CLAUDE.md`).

No escribas nada hasta que el usuario confirme. Reglas:

- Nunca sobrescribas un agente existente. Si le falta `model`, propón añadirlo y muestra el diff.
- Los JSON de settings se fusionan, nunca se reemplazan.
- Los MCP no se desactivan automáticamente: solo se recomienda cuáles quitar.

## 3. Aplicar

| Paso | Destino | Plantilla |
| --- | --- | --- |
| 3.1 Explore en Haiku (solo si no existe) | `~/.claude/agents/Explore.md` | `templates/agents/Explore.md` |
| 3.2 Especialistas | `.claude/agents/implementer.md`, `reviewer.md`, `test-runner.md` | `templates/agents/` |
| 3.3 Modelo de respaldo | fusionar en `.claude/settings.json` | `templates/settings-env.json` |
| 3.4 Estado en disco | `docs/plan.md`, `docs/progress.md` | `templates/docs/` |
| 3.5 Modo de trabajo | añadir sección a `CLAUDE.md` | `templates/claude-md-section.md` |
| 3.6 Comandos diarios | `.claude/commands/siguiente-tarea.md`, `tarea-rapida.md` | `templates/commands/` |

Notas por paso:

- **3.1:** la plantilla lleva `omitClaudeMd: true`. El Explore integrado no carga CLAUDE.md; el sustituto tampoco debe cargarlo o se come parte del ahorro.
- **3.2:** adapta `tools` y los comandos de test al stack detectado (`package.json`, `pyproject.toml`, `wrangler.toml`, `netlify.toml`…). Sustituye los marcadores `{{…}}` de las plantillas; si un comando no aplica, borra su línea.
- **3.3:** si el usuario lo prefiere global, fusiona en `~/.claude/settings.json`; si lo quiere solo para él y no para el resto del equipo, en `.claude/settings.local.json`.
- **3.4 Modo A:** crea el plan con tareas numeradas a partir de lo que cuente el usuario (pregúntale el objetivo si no lo ha dicho). Cada tarea: título, alcance en una frase, criterio de hecho y Tipo.
- **3.4 Modo B:** reconstruye el plan desde el estado real: `git log` reciente, `grep -rn "TODO\|FIXME"`, issues abiertas si hay `gh`, y lo que diga el usuario. Marca como hecho lo ya hecho. Pide que valide el plan antes de seguir.
- **3.4 (ambos modos):** clasifica cada tarea pendiente como `rápida` u `orquestada` según la regla de decisión y anótalo en la columna Tipo. Es la única vez que se clasifica.
- **3.5:** si CLAUDE.md supera ~2.500 tokens, propón mover las secciones de referencia (convenciones detalladas, documentación de API) a `docs/` y dejar en CLAUDE.md solo un enlace a cada una. Añade la sección sin ampliarla: se carga en cada turno y en cada subagente.

## 4. Verificación y cierre

- Relee cada fichero creado y comprueba que el frontmatter YAML es válido.
- Si `~/.claude/agents/` o `.claude/agents/` no existían antes, avisa de que puede hacer falta reiniciar Claude Code para que cargue los agentes nuevos.
- Indica al usuario cómo comprobarlo:
  - `/agents` para ver los agentes cargados y sus modelos.
  - `/context` al inicio de la siguiente sesión, para comparar con el diagnóstico.
  - En la primera sesión con `/siguiente-tarea`, revisar el uso por modelo: `/tasks` muestra el modelo de cada subagente mientras corre. Si Opus sigue concentrando casi todo, el enrutado no se aplica. Revisa por este orden: `CLAUDE_CODE_SUBAGENT_MODEL_FORCE`, la lista `availableModels`, la versión de Claude Code (antes de la 2.1.251 la variable de entorno iba primero) y el orden de prioridad actual: override en la invocación > `model` del frontmatter > `CLAUDE_CODE_SUBAGENT_MODEL` > modelo de la sesión.
  - Prueba A/B, midiendo cada sesión con `/usage`: compara una tarea hecha como antes (una sola sesión larga) con otra parecida hecha con `/siguiente-tarea`. Compara también una tarea rápida hecha con `/tarea-rapida` frente a otra parecida hecha con `/siguiente-tarea`. Si `/tarea-rapida` no sale más barata, revisa la regla de decisión.
- Recuerda que los agent teams multiplican el consumo (~7x cuando los compañeros trabajan en modo plan). Solo para trabajo paralelo realmente independiente.

Cierra con un resumen: ficheros creados o modificados, las 3 mejoras aplicadas y la mejora pendiente más relevante (normalmente, desactivar MCP que no se usan).
