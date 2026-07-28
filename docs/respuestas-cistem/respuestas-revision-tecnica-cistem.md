# Respuestas a la Revisión Técnica — CISTEM

> Documento de respuesta a las dos revisiones técnicas enviadas por CISTEM:
> **(1) Propuesta de Integración API (CRM)** y **(2) Endpoints de Reportes (Administrativo)**.
> Agradecemos la revisión. Abajo respondemos **punto por punto** cada duda/observación, marcamos las **preguntas de vuelta** que necesitamos de su lado , y señalamos con los pocos puntos que quedan **por definir internamente** de nuestro lado.

---

# Parte 1 — Propuesta de Integración API (CRM)

## A. Cargas / Consumo de combustible

| Campo / duda | Respuesta Energy |
|---|---|
| `folio` (proponen TicketID entero) | De acuerdo. Se usa **TicketID como llave única e idempotente** de la carga. |
| `estacion_id` (entero) | De acuerdo, identificador numérico. |
| `empresa_id` ¿= ClienteID? | **Sí, `empresa_id` = `ClienteID`.** |
| `colaborador_id` | Representa a la **persona (chofer/operador)** dueña de la credencial. Es una entidad que **administra el CRM**. *Ver pregunta de vuelta #1.* |
| `credencial_codigo`, `producto`, `litros`, `precio_por_litro`, `total` | Sin cambios. |
| `moneda` | Constante **MXN**. |
| `metodo_pago` (catálogo) | Catálogo esperado: **`credito` / `debito`** (el `contado` aplica solo a clientes de piso B2C, fuera de este alcance). |
| `vehiculo_placa`, `fecha` | Sin cambios. |
| `estatus` (definir significado) | **`confirmada`** = venta válida completada · **`cancelada`** = anulada en el momento · **`reversada`** = revertida posteriormente. *Ver pregunta de vuelta #2.* |
| `actualizado_en` | Corresponde a **última modificación** del registro (lo usamos para sincronización incremental y para detectar cancelaciones). |

## B. Crédito de clientes

| Campo / duda | Respuesta Energy |
|---|---|
| `modalidad` (¿"prepago" = débito?) | Sí. Nuestro "prepago/monedero" **corresponde a su esquema de clientes de débito**. Catálogo: `credito` / `debito`. |
| `linea_credito`, `saldo_disponible` | Sin cambios. |
| `adeudo_actual` (definir cálculo) | **Por definir internamente.** Confirmaremos qué representa (por cobrar vigente vs. saldo vencido vs. consumo no facturado). |
| `consumo_mes_actual` (¿litros o importe?) | **Ambos**: nos interesa `consumo_mes_litros` **y** `consumo_mes_importe`. |
| `moneda` | MXN. |
| `actualizado_en` | Última actualización del saldo. |

## C. Empresas

CISTEM observa que Razón Social, RFC, modalidad y estatus ya forman parte del registro de cada Cliente, y propone integrarlos con Crédito para evitar duplicidad.

 **De acuerdo con la consolidación.** Preferimos un **único endpoint de Cliente** que devuelva **identidad + datos fiscales + crédito** en una sola respuesta. Reduce llamadas y evita duplicar información.

## D. Colaboradores

**Colaborador = la persona (chofer/operador)** a la que se le asigna una credencial. Es una entidad que el **CRM administra** (nombre, teléfono, límites). *Ver pregunta de vuelta #1.*

## E. Vehículos

| Campo / duda | Respuesta Energy |
|---|---|
| `vehiculo_id` (identificador numérico) | De acuerdo. |
| `placa`, `economico`, `odometro_ultimo`, `estatus` | Sin cambios. |
| `tipo` (definir significado) | Es la **clasificación de la unidad** (automóvil, tractocamión, camioneta, etc.). |
| `producto_default` (puede tener varios) | Buen punto. Se cambia a **`productos_autorizados` (arreglo)** — el catálogo de productos autorizados para la unidad. |

## F. Estaciones y Productos

 Sin observaciones — conforme a la estructura propuesta. Gracias.

---

# Parte 2 — Endpoints de Reportes (Administrativo)

## A. Flujo Vehicular

- **¿Solo horas pico o detalle?** → **Detalle completo por hora**; el cálculo de "hora pico" lo hacemos nosotros.
- **¿Periodo?** → **Rango de fechas parametrizable** (no fijo semanal).
- **¿Por qué métrica?** → Que el endpoint devuelva **las tres** por hora: **número de cargas, litros e importe**. Nosotros elegimos la métrica del análisis.

## B. Indicadores Operativos

 Sin observaciones — conforme a la estructura propuesta.

## C. Venta de Aditivos por Despachador

| Duda | Respuesta Energy |
|---|---|
| `despachador_id` (numérico) | De acuerdo. |
| ¿Solo aceites/aguas/pinos u otros productos? | **Por definir internamente.** |
| ¿Cantidades = piezas o importe? | **Ambos** (piezas e importe). |
| ¿Todas las ventas / solo efectivo / solo liquidación? | **Por definir internamente** (base de cálculo de comisión). |

## D. Comparativo Mensual

**¿Cómo se calcula el % de variación?** → No es necesario que CISTEM lo calcule. Basta con que entreguen los **valores del mes actual y del mes anterior**; el **porcentaje lo calculamos nosotros**.

## E. Consulta de Saldos

| Duda | Respuesta Energy |
|---|---|
| `empresa_id` = ClienteID | Sí. |
| ¿Aplica solo a clientes de crédito? | Aplica a **crédito** (línea / adeudo) y también nos interesa **débito** (saldo de monedero). Que devuelva lo que corresponda según la **modalidad** del cliente. |
| ¿Cómo se calcula el Adeudo? | **Por definir internamente** (mismo punto que B. Crédito). |

## F. Facturas por Fecha

| Duda | Respuesta Energy |
|---|---|
| `empresa_id` = ClienteID | Sí. |
| `folio` = Serie + Folio | De acuerdo, con ese formato. |
| ¿Todas las facturas o por empresa? | **Parametrizable**: con `empresa_id` filtra por empresa; sin él, todas las del periodo (paginado). |
| ¿UUID CFDI obligatorio o informativo? | **Informativo/deseable** — si está disponible, inclúyanlo (nos sirve para conciliación); no bloquea. |

## G. Consumos de Tarjeta por Estación

| Duda | Respuesta Energy |
|---|---|
| ¿Qué representa `colaborador_id`? | La **persona (chofer/operador)** dueña de la credencial. *Ver pregunta de vuelta #1.* |
| ¿Solo débito o también crédito? | **Ambas modalidades.** |
| ¿Detalle o agrupado? | **A detalle** (por consumo). Nosotros agregamos del lado del CRM. |

## H. Catálogo de Clientes

**¿Consulta por RFC o catálogo completo?** → **Ambos modos**:
- Consulta puntual por **RFC** (para validar al momento de facturar).
- **Catálogo completo** paginado (para la carga/sincronización inicial).

## I. Ganancia por Precio

| Duda | Respuesta Energy |
|---|---|
| ¿Cómo se calcula el margen? | `margen = precio_venta − costo`. |
| ¿Qué costo (último / vigente / promedio)? | **Por definir internamente** (lo confirmaremos de nuestro lado). |

*(La sección de Clientes de Piso B2C se retira de este documento; se abordará en un documento aparte de alcance B2C/CRM.)*

---

# Preguntas de vuelta a CISTEM

1. **Portador de la credencial.** ¿CISTEM guarda un **identificador de la persona/portador** por cada tarjeta, o **únicamente el código de la tarjeta** ligado al ClienteID?
 - Si guardan la persona → nos exponen ese `colaborador_id` y lo usamos directamente.
 - Si solo tienen la tarjeta → sin problema: usamos `credencial_codigo` como enlace y la persona (colaborador) la administramos en el CRM. En ese caso `colaborador_id` puede venir vacío en el feed de cargas.
2. **Cancelaciones / reversas.** Cuando una carga se cancela o se revierte, ¿lo reflejan como un **registro nuevo** o como un **cambio de estatus** sobre la carga original?
3. **Convenciones técnicas.** ¿Nos confirman esquema de **autenticación**, disponibilidad de **ambiente de pruebas (sandbox)**, **formato** de respuesta (JSON/CSV), soporte de **consulta incremental / paginación** y, de ser posible, **webhooks**?

---

# Puntos por definir de nuestro lado

Estos quedan pendientes de confirmación interna; los cerraremos a la brevedad:

1. **Adeudo** — forma de cálculo / qué representa.
2. **Aditivos** — qué productos se consideran.
3. **Aditivos** — base de cálculo de la comisión (todas las ventas / efectivo / liquidación).
4. **Costo del margen** — qué costo utilizar (último / vigente / promedio).

---

## Resumen

De la revisión de CISTEM, **la gran mayoría de los campos quedan resueltos y confirmados.** Restan **4 puntos por definir de nuestro lado** y **3 preguntas de vuelta** para CISTEM. Con eso podemos cerrar el contrato de integración. Quedamos atentos a sus comentarios.
