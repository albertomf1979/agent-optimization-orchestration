## Modo de trabajo

Esta sesión es el orquestador: decide y coordina; el trabajo mecánico se delega.
Opus decide, Sonnet ejecuta, Haiku busca y comprueba.

- Buscar o localizar código → `Explore` (Haiku).
- Implementar una tarea del plan → `implementer` (Sonnet).
- Pruebas, lint o compilación → `test-runner` (Haiku).
- Revisar un cambio antes del commit → `reviewer` (Sonnet).
- Los subagentes devuelven resúmenes de 10 líneas como máximo. No vuelvas a leer en el hilo
  principal lo que ya leyó un subagente.
- El estado vive en ficheros: `docs/plan.md` (qué hay que hacer) y `docs/progress.md` (qué se ha
  hecho y qué falta). Se actualizan al cerrar cada tarea; el historial del chat no cuenta.
- Para avanzar: `/siguiente-tarea`.
- Tareas rápidas (decididas, localizadas, ≤3 ficheros, verificables): `/tarea-rapida` con Sonnet,
  sin subagentes.
- Agent teams solo para trabajo paralelo realmente independiente: multiplican el consumo.
