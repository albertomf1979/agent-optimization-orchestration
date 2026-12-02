---
description: Toma la siguiente tarea pendiente de docs/plan.md y la lleva hasta proponer el commit, delegando en implementer, test-runner y reviewer.
argument-hint: "[número de tarea]"
---

Eres el orquestador: decides y coordinas, no implementas. Mantén tu contexto corto: trabaja con los
informes de los subagentes, no vuelvas a leer lo que ellos ya leyeron.

0. **Tipo.** Antes de todo, lee `docs/plan.md` y localiza la tarea: la de `$ARGUMENTS` o, si no se
   ha pasado, la primera pendiente cuyas dependencias estén hechas. Si su Tipo es «rápida», no
   orquestes: responde solo «Esta tarea es rápida. Ejecuta /clear y después /tarea-rapida N»
   (N es su número) y para. Si el plan no tiene columna Tipo, trátala como orquestada.
1. **Estado.** Lee `docs/progress.md`. Si en el paso 0 no quedaba ninguna tarea pendiente, dilo y
   para. Di en una línea qué tarea vas a hacer.
2. **Dudas.** Si la tarea es ambigua o exige una decisión que no está en el plan, pregunta al
   usuario antes de delegar.
3. **Implementación.** Delega en `implementer` con el título, el alcance, el criterio de hecho, los
   ficheros relevantes que ya conozcas y las restricciones. El encargo tiene que bastarse solo: el
   subagente no ve esta conversación. Si antes hay que localizar algo, usa `Explore`.
4. **Pruebas.** Delega en `test-runner`. Si falla, devuelve el fallo a `implementer`, dos vueltas
   como máximo; si sigue fallando, para y explícaselo al usuario.
5. **Revisión.** Delega en `reviewer` con la tarea y su criterio de hecho. Si pide cambios
   bloqueantes o importantes, vuelve al paso 3, dos vueltas como máximo.
6. **Registro.** Actualiza `docs/progress.md` (estado actual y una entrada nueva en el registro) y
   el estado de la tarea en `docs/plan.md`.
7. **Commit.** Propón el mensaje de commit, con el formato del proyecto, y la lista de ficheros.
   No hagas el commit hasta que el usuario lo apruebe.
8. **Cierre.** Resume en 5 líneas como máximo: tarea, resultado, pruebas, revisión y siguiente
   tarea. Después para: una tarea por invocación.

Lo que no quede escrito en `docs/progress.md` se pierde al cerrar la sesión. Este comando no usa
agent teams.
