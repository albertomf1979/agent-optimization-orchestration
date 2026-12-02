---
description: Ejecuta una tarea pequeña y ya decidida con Sonnet, sin orquestar
model: sonnet
argument-hint: "<tarea o nº de tarea del plan>"
---

La tarea es: $ARGUMENTS. Si es un número, léela en `docs/plan.md`.

Hazla directamente, sin subagentes:

1. Lee solo los ficheros imprescindibles.
2. Haz el cambio.
3. Ejecuta los tests afectados.
4. Si la tarea viene del plan, márcala como `hecha` en `docs/plan.md`. Si existe
   `docs/progress.md`, añade una entrada al registro.
5. No hagas el commit: propón el mensaje y espera a que el usuario lo apruebe.
6. Resume en 5 líneas como máximo: qué cambiaste, el resultado de las pruebas y el commit
   propuesto.

Si durante el trabajo descubres que la tarea no cumple la regla (hay que explorar el código o
decidir algo), para. Si viene del plan, cambia su Tipo a `orquestada` en `docs/plan.md`, para que
`/siguiente-tarea` no la devuelva aquí. Después recomienda `/siguiente-tarea` en lugar de seguir.
