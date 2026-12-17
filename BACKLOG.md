# Backlog del Orquestador Paco

Lista de trabajo para el avance diario. Se toma **la primera tarea sin marcar que
no dependa de Francisco**, se implementa completa, se prueba y se marca.

Reglas del proyecto:

- Sólo HTML, CSS y JavaScript puro. Sin frameworks ni paso de build.
- Todo en español.
- No se inventan cifras: lo que no viene de datos reales se rotula **Simulado**.
- Nunca se versiona `data-real/`, tokens ni credenciales.
- Lo que requiera inicio de sesión en Power BI, datos reales o una decisión de
  negocio no se hace ni se pregunta en el momento: se anota en
  [PENDIENTES.md](PENDIENTES.md) y se revisa los miércoles.

## Por hacer (no dependen de Francisco)

- [ ] **Página de pruebas.** `pruebas.html` que cargue el ejemplo y verifique, sin
      librerías, que cada módulo renderiza sin `NaN`, `undefined` ni tablas vacías
      en los 5 períodos y todos los perímetros.
- [ ] **Paco AI: clientes.** Responder "los 10 clientes más importantes" con los
      clientes ya extraídos por sociedad (bloque `sociedades.clientes`), indicando
      que incluye empresas relacionadas.
- [ ] **Módulo Comercial → Clientes.** Tabla de principales clientes por sociedad
      con venta, participación, margen y variación, usando los datos ya extraídos.
- [ ] **Home: cumplimiento.** Agregar a las alertas las plantas de Morteros bajo
      90% de su meta y mostrar el cumplimiento de producción de Hormigones.
- [ ] **Aviso de datos antiguos.** Si la fecha de corte tiene más de 3 días,
      mostrarlo en la cabecera en ámbar, con la instrucción para actualizar.
- [ ] **Gráfico en los módulos de empresa.** Evolución mensual de venta y margen
      con Chart.js (y el respaldo nativo ya existente), además de la tabla.
- [ ] **Exportar tablas a CSV** desde los módulos de empresa, adhesivos,
      producción y presupuesto.
- [ ] **Sugerencias del panel de Paco AI.** Reemplazar las que siguen llevando a
      respuestas simuladas por preguntas que se responden con datos reales.
- [ ] **Revisión en móvil.** Las tablas nuevas deben poder leerse en pantallas
      angostas (desplazamiento horizontal controlado, columnas prioritarias).
- [ ] **Módulos genéricos restantes.** Los que sigan en "Listo para conectar"
      deben decir con claridad qué fuente les falta, enlazando a PENDIENTES.md.
- [ ] **Limpieza de `script.js`.** El texto de consola y los comentarios aún
      dicen "datos simulados" de forma incondicional.
- [ ] **Tareas en modo de ejemplo.** Personal → Tareas mezcla pendientes calculados con
      textos fijos sobre las fuentes reales; en `?ejemplo=1` deberían omitirse los fijos.
- [ ] **Ejemplo al abrir desde el disco.** `?ejemplo=1` sólo funciona con `serve.ps1`;
      evaluar una copia `.js` del ejemplo para que también cargue con `file://`.

## Dependen de Francisco (ver PENDIENTES.md)

- [ ] Línea Pinturas y demás plantas con detalle por familia (requiere extracción).
- [ ] Cuentas por cobrar y caja (falta la fuente).
- [ ] Presupuesto de Hormigones en pesos, Cementos, Minera y Distribuidora.
- [ ] Producción de las plantas de Morteros, Adhesivos y Pinturas.
- [ ] Perú (modelos de Operaciones Morteros Perú).

## Hecho

- [x] Home con datos reales de Power BI: KPIs, gráfico, sociedades, alertas, resumen.
- [x] Módulo por sociedad: resumen, evolución, desglose y principales clientes.
- [x] Grupo TX → Adhesivos: margen por mes y por familia.
- [x] Operaciones → Producción (Hormigones, m³ contra presupuesto).
- [x] Finanzas → Presupuesto (metas de Morteros por planta).
- [x] Personal → Tareas con pendientes calculados desde los datos.
- [x] Carga de datos también al abrir `index.html` desde el disco.
- [x] Datos de ejemplo: `data/powerbi-ejemplo.json` (ficticio, `tools/generar-ejemplo.ps1`)
      y modo `?ejemplo=1`, probado en los 5 períodos, 6 perímetros y 13 módulos.
