# Pendientes para Francisco · se revisan los miércoles

Bloqueos y preguntas que no se pueden resolver sin él. Durante la semana no se
le interrumpe: se anotan aquí y se sigue con otra tarea del
[BACKLOG.md](BACKLOG.md).

Este archivo es público mientras el repositorio lo sea: **no se escriben cifras,
nombres de clientes ni de personas**. El detalle numérico se ve en el propio
Orquestador con los datos locales.

Formato de cada entrada: fecha · qué bloquea · qué se necesita · recomendación.

## Abiertos

### Accesos y automatización

- **2026-12-16 · Tareas programadas en la nube bloqueadas.** Las ejecuciones en
  la nube terminan con el error "la organización deshabilitó el acceso por
  suscripción para Claude Code". *Se necesita:* que el administrador de la
  organización en Claude habilite ese acceso, o definir una clave de API.
  *Recomendación:* habilitar el acceso; sin eso no hay avance diario desatendido.
- **2026-12-16 · GitHub no conectado a Claude.** Aun con lo anterior resuelto,
  las tareas en la nube no pueden clonar ni subir cambios. *Se necesita:*
  conectar GitHub en https://claude.ai/connect-github (o ejecutar `/web-setup`).
- **2026-12-16 · Repositorio público.** No contiene cifras, pero sí nombres e
  identificadores del área de trabajo y de los modelos de Power BI.
  *Se necesita:* decidir si pasa a privado. *Recomendación:* privado.
- **2026-12-16 · Actualización de los datos.** Los datos reales son una foto de
  fines de noviembre; refrescarlos exige el inicio de sesión de Francisco en
  Microsoft. *Se necesita:* decidir cada cuánto se actualizan y si se quiere un
  acceso de sólo lectura que no dependa de su inicio de sesión.
  *Recomendación:* registro de aplicación de sólo lectura.

### Datos en Power BI

- **2026-11-25 · Una sociedad sin despachos en el modelo desde fines de abril.**
  Desde entonces su venta aparece como una planta dentro de otra sociedad.
  *Se necesita:* confirmar con quien mantiene el modelo si la operación cambió
  de sociedad o de sistema.
- **2026-11-25 · Costo sin cargar en esa planta.** Su venta figura casi sin
  costo, lo que infla el margen de la sociedad que la contiene.
  *Se necesita:* que se cargue el costo en el modelo.
- **2026-11-25 · Presupuesto de Hormigones en volumen.** Se cumple con holgura
  todos los meses; parece desactualizado. *Se necesita:* confirmar si está
  vigente o entregar el actual.

### Decisiones de negocio

- **2026-11-25 · Presupuesto oficial.** ¿Las metas comerciales del BSC son el
  presupuesto oficial de Morteros? ¿Dónde está el del resto de las sociedades y
  el consolidado?
- **2026-11-25 · Cuentas por cobrar.** En Power BI sólo hay cartera de una
  sociedad y está atrasada. ¿Cuál es la fuente de la cartera del grupo?
- **2026-11-25 · Caja.** Ningún modelo trae saldos de caja o bancos. ¿De dónde
  debe salir (tesorería, banco, planilla)?
- **2026-11-25 · Producción.** ¿Qué se entiende por "cumplimiento de producción"
  en las plantas que no son de hormigón, y contra qué plan se mide?

## Resueltos

_(vacío)_
