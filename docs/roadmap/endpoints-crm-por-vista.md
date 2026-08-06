# Contrato de datos por vista — endpoints a solicitar al back (BD)

Objetivo: listar, vista por vista del CRM, el endpoint que se necesita y los campos exactos que debe devolver. Los nombres de campo son los que ya usan los seeds DEMO y los componentes del CRM. Pero los campos se deben devolver tal como prefiera el equpo de BD, bajo las keys que consideren y migramos la adaptabilidad.

Convencion: BD es la fuente de verdad; el CRM lee. Cada endpoint alimenta una vista concreta. La lista devuelve lo justo para cada row; el detalle devuelve mas campos (los que esa vista muestra).

Rutas mostradas como referencia siguen el estilo ya montado en el CRM (`/api/v1/accounts/:account_id/...`). El back puede exponerlas y el CRM las consume/sincroniza.

Formato general esperado:
- Fechas: ISO 8601 (`YYYY-MM-DD` o `YYYY-MM-DDTHH:MM:SSZ`).
- Montos: numero decimal; incluir `moneda` (default MXN).
- Listados: paginados (`page`, `per_page`) con `meta: { current_page, total_count, total_pages }`.
- Cada recurso trae un identificador estable de BD (`external_id` / folio) para sincronizar.

---

## B2B (Cuenta 1) — Empresas

### 1. Lista de empresas
Vista: `/app/accounts/1/companies`
Endpoint: `GET /companies` (index)
Parametros: `page`, `per_page`, `search` (nombre/dominio), filtro por `semaforo`, orden (nombre, num_contactos).
Devuelve por cada empresa (campos que pinta el row):
- `id` / `external_id`
- `nombre`
- `sitio_web` (dominio, si se captura)
- `descripcion` (texto corto, opcional)
- `avatar_url` (opcional)
- `total_vehiculos` (numero de unidades/contactos ligados a la empresa)
- `saldo_disponible`
- `actualizado_en` (se muestra como "actualizado hace X")
- `semaforo` (verde | amarillo | naranja | rojo)
- `health_score` (0-100)

Nota: saldos completos, modalidad, fecha de alta y moneda NO se muestran en el row; van en el detalle (punto 2).

### 2. Detalle de empresa — resumen financiero + salud
Vista: `/app/accounts/1/companies/:id` (panel financiero + salud + semaforo + graficas)
Endpoint: `GET /companies/:id/financials`
Devuelve:
- Datos base: `id`, `nombre`, `sitio_web`, `fecha_alta`, `modalidad` (credito | debito | prepago), `moneda`
- Saldos: `saldo_inicial`, `saldo_disponible`, `saldo_pendiente`, `linea_credito`
  - Nota: la vista muestra `saldo_inicial` si es prepago, o `linea_credito` si es credito.
- Consumo del mes: `consumo_mes_litros`, `consumo_mes_importe`
- Consumos realizados vs pendientes (requisito del correo): `consumo_realizado_importe`, `consumo_pendiente_importe` (o derivarlos de los movimientos tipo `consumo` por `estatus`, punto 3).
- Cobranza: `proximo_vencimiento`, `dias_vencido`
- `semaforo`, `health_score` y `health_factors` (desglose 0-100 por factor): `frecuencia`, `tendencia_consumo`, `puntualidad_pago`, `uso_beneficios`, `recencia`, `tendencia_ticket`.
- Comparativo mensual (serie para grafica): lista `{ mes, litros, importe }` (ultimos ~6-12 meses)
- Comportamiento de consumo (serie): lista `{ periodo, litros, importe, ticket_promedio }`
- `sincronizado_en` (ultima actualizacion en BD)

### 3. Detalle de empresa — estado de cuenta (cargos y abonos)
Vista: `/app/accounts/1/companies/:id` (tabla de estado de cuenta)
Endpoint: `GET /companies/:id/movements` (paginado, filtros `tipo`, `fecha`)
Devuelve por cada movimiento:
- `id` / `external_id`
- `fecha`
- `tipo` (cargo | abono | consumo | pago | ajuste)
- `concepto`
- `monto`
- `saldo_resultante`
- `referencia` (folio/ticket)
- `estatus` (realizado | pendiente)

---

## B2C (Cuenta 2) — Clientes individuales

### 4. Dashboard de inteligencia comercial B2C
Vista: `/app/accounts/2/b2c/dashboard`
Endpoint: `GET /b2c_dashboard` — parametros: `start_date`, `end_date`, `station`.
El dashboard muestra estas secciones. El back puede devolverlas ya calculadas, o proveer solo el feed por cliente (recargas, canjes y atributos de lealtad; puntos 5-8) y el CRM las calcula — a definir con back.
- `operations`: `total_litros`, `total_venta`, `total_recargas`, `ticket_promedio`, `stations_active`, `by_station`, `by_fuel`, `fuel_prices` (precio prom. por combustible), `by_payment` (por metodo de pago).
- `loyalty`: `total_registered`, `tiers` (por nivel), `segments` (por segmento), `puntos_emitidos`, `puntos_canjeados`, `canjes_count`, `tasa_canje`, `top_products`, `contactability` (`whatsapp_pct`, `email_pct`, `phone_pct`).
- `geography`: `by_postal_code`, `by_favorite_station`, `by_city`, `total_postal_codes`.
- `retention`: `activity` (activos/tibios/frios/inactivos + %, segun `ultima_recarga`), `ltv_by_tier` (por nivel: count, litros prom., recargas prom., valor prom.), `new_this_month`.
- `trends`: `weekly_volume` (por semana: litros/recargas/venta), `new_contacts_weekly`.
- `alerts`: lista `{ type, message, metric }` (ej. clientes Oro inactivos, estaciones a la baja, CP en crecimiento, Bronce candidatos a Plata, optin WhatsApp).

### 5. Lista de clientes (contactos)
Vista: `/app/accounts/2/contacts`
Endpoint: `GET /contacts` (o `GET /clientes`) — index paginado. Parametros: `page`, `search`, filtro `es_energy_club`.
Campos que pinta el row:
- `id` / `folio` (ID de tarjeta Energy Club)
- `nombre`, `email`, `telefono`
- `ciudad`, `pais` (country_code)
- `puntos_disponibles`
- `ultima_recarga` (fecha)
- `es_energy_club` (bool) — para el badge
- `loyalty_group` (nivel)

Ademas, el registro de cada cliente debe traer estos atributos (no se ven en el row, pero los usan el detalle, el dashboard y la segmentacion):
- `segmento`
- `litros_acumulados`, `estacion_favorita`
- `codigo_postal`
- `optin_whatsapp` (bool)
- `fecha_registro` (alta del cliente)
- `es_despachador` y `estacion_asignada` (para antifraude; ver punto 12)

### 6. Detalle de cliente — Puntos
Vista: `/app/accounts/2/contacts/:id` (pestana Puntos)
Endpoint: `GET /clientes/:id` (o `.../puntos`)
Devuelve:
- `puntos_disponibles`
- `litros_acumulados`
- `loyalty_group` (nivel)
- `folio`
- `ultima_recarga`
- `es_energy_club`
- `productos_canjeados` (conteo, o la lista completa para la pestana Canjes)

### 7. Detalle de cliente — Historial de recargas
Vista: `/app/accounts/2/contacts/:id` (pestana Recargas)
Endpoint: `GET /clientes/:id/recargas` (paginado)
Devuelve por cada recarga:
- `fecha`
- `estacion`
- `tipo_combustible` (Magna | Premium | Diesel)
- `litros`
- `precio_por_litro`
- `total`
- `metodo_pago`
- `capturado_por` / `empleado_id` (quien registro la venta — clave para antifraude, ver punto 10)

### 8. Detalle de cliente — Productos canjeados
Vista: `/app/accounts/2/contacts/:id` (pestana Canjes)
Endpoint: `GET /clientes/:id/canjes` (paginado)
Devuelve por cada canje:
- `fecha`
- `producto`
- `puntos_usados`
- `estacion` (donde se canjeo, si aplica)

---

## B2C — Flotillas

### 9. Dashboard de flotillas
Vista: `/app/accounts/2/fleets`
Endpoint: `GET /energy_fleets/dashboard`
Devuelve agregados:
- Totales: `num_flotillas`, `num_unidades`, `litros_total`, `puntos_total`
- Distribucion `por_tipo` (uber/taxi/escolar/carga/otro): conteos
- Distribucion `por_semaforo`: conteos
- `top_flotillas`: lista `{ id, nombre, litros, num_unidades }`

### 10. Lista de flotillas
Vista: `/app/accounts/2/fleets` (cada row)
Endpoint: `GET /energy_fleets` (index)
Devuelve por cada flotilla:
- `id` / `external_id`
- `nombre`
- `tipo` (uber | taxi | escolar | carga | otro)
- `lider_nombre`
- `num_unidades`
- `semaforo`
- `health_score`
- `puntos_disponibles`
- `estatus` (activa | inactiva)

### 11. Detalle de flotilla
Vista: `/app/accounts/2/fleets/:id`
Endpoints:
- `GET /energy_fleets/:id/financials` — mismos campos que el financiero de empresa (punto 2), a nivel flotilla
- `GET /energy_fleets/:id/movements` — mismo esquema de estado de cuenta (punto 3)
- `GET /energy_fleets/:id/members` — unidades de la flotilla; por cada una (columnas de la tabla): `id`, `nombre` (conductor), `vehiculo` (modelo), `placa`, `litros_acumulados`, `ultima_recarga`.
- Lealtad de flotilla (panel): `puntos_disponibles`, `puntos_emitidos`, `puntos_canjeados`, `litros_flotilla`, `nivel`, `lider_nombre`, `canjes_recientes[]` (cada uno: `producto`, `puntos_usados`).

---

## B2C — Antifraude

### 12. Alertas antifraude
Vista: `/app/accounts/2/fraud-alerts`

Que es: modulo que genera alertas cuando una tarjeta presenta un comportamiento inusual, para prevenir el mal uso de los beneficios/puntos, tanto de colaboradores como de clientes.

Por que: por ejemplo, un despachador registra las cargas de clientes de mostrador a SU propia tarjeta para acumular puntos que no le corresponden; o una tarjeta muestra un volumen o frecuencia de carga fuera de su patron habitual. El area comercial revisa cada alerta y la marca como revisada o descartada.

La vista muestra, por cada alerta:
- `tipo`: `volumen_alto` (litros muy por encima de lo normal), `frecuencia_alta` (demasiadas cargas en pocos dias), `multi_estacion` (cargas en varias estaciones el mismo dia), `pico_puntos` (salto subito de consumo/puntos).
- `severidad` (baja | media | alta)
- `score` (que tan anomala es)
- `estatus` (nueva | revisada | descartada)
- `detalle` (contexto: las cifras que dispararon la alerta)
- `detectado_en` (fecha/hora)
- Contacto: `nombre`, `telefono`, `es_despachador`, `estacion_asignada`

Datos que se necesitan del feed para poder detectarlas:
- Recargas (punto 7) con `capturado_por` / `empleado_id` y `estacion` — clave para atribuir quien registro cada carga.
- Marca de `es_despachador` y `estacion_asignada` por cliente (punto 5), para distinguir cuentas de personal.

Nota: como se generan las alertas (el CRM las calcula a partir de ese feed, o el back las expone si ya las detecta) queda a decision del back.

---

## Energy Club — Buscador por folio

### 13. Buscar por folio de tarjeta
Vista: `/app/accounts/2/energy-club`
Endpoint: `GET /energy_club_contacts/lookup?folio=`
Devuelve las coincidencias; por cada una:
- `id`, `folio`, `nombre`, `telefono`, `email`
- `puntos_disponibles`, `loyalty_group`, `es_energy_club`
- `missing`: `{ nombre, telefono, email }` (que datos faltan)

### 14. Completar datos del folio
Vista: `/app/accounts/2/energy-club` (accion "Completar datos")
Proposito: rellenar/corregir datos de contacto faltantes de un registro de lealtad identificado por su folio, cuando el cliente llega con su tarjeta pero su registro esta incompleto.

Endpoint: `POST /energy_club_contacts/complete`
Body:
- `contact_id` (o `folio`) — requerido, identifica el registro.
- `nombre` (string, opcional)
- `telefono` (string, formato E.164 `+52...`, opcional)
- `email` (string, opcional)
Solo se actualizan los campos presentes y no vacios (semantica PATCH parcial).

Reglas de negocio:
- Actualiza unicamente los campos provistos. DEFINIR: si sobrescribe un campo que ya tenia valor, o solo rellena los vacios (recomendado: rellenar vacios; permitir correccion pero registrando el cambio).
- No modifica `es_energy_club` (la membresia se gestiona por otro flujo).

Validaciones:
- `telefono`: formato valido.
- `email`: formato valido.
- Unicidad: si el `telefono` o `email` provisto YA pertenece a OTRO cliente -> no actualizar y devolver 409 con el registro en conflicto. Suele indicar un duplicado que deberia FUSIONARSE (endpoint 15) en vez de completarse.

Respuesta (200): el cliente actualizado (campos de #13) con `missing` recalculado.

Errores:
- `404` folio/contact no encontrado.
- `422` validacion (telefono/email mal formado).
- `409` telefono/email ya usado por otro registro; incluir `conflicto: { contact_id, folio, nombre }`.

Efectos / auditoria: registrar quien completo, cuando y que campos cambiaron (valor anterior -> nuevo).

Decision clave (fuente de verdad): BD es la fuente. DEFINIR si esta escritura se propaga a BD (write-through) o si BD expone su propio endpoint de actualizacion que el CRM invoca. La data de lealtad debe quedar consistente en BD; si solo se escribe en el CRM, la proxima sincronizacion la revierte.

### 15. Fusionar registros (tarjeta anterior + registro nuevo)
Vista: `/app/accounts/2/energy-club` (accion "Fusionar")
Proposito: cuando existe un registro viejo (folio de tarjeta fisica, con puntos e historial, datos incompletos) y uno nuevo (registrado con nombre/telefono completos), consolidarlos en UN solo cliente sin perder puntos ni historial.

Endpoint: `POST /energy_club_contacts/merge`
Body:
- `base_contact_id` — el que se CONSERVA (superviviente).
- `mergee_contact_id` — el que se ABSORBE y se elimina/inactiva.
- (Opcional) permitir identificar por `folio` en vez de id.

Reglas de consolidacion, campo por campo (DEFINIR con back):
- Identidad (nombre, telefono, email): gana el `base`; los campos vacios del base se rellenan con los del mergee.
- Puntos disponibles: DECISION DE NEGOCIO CLAVE — se SUMAN los saldos de ambos (el cliente acumulo en las dos tarjetas) o se conserva solo el del base. Para lealtad lo natural es SUMAR. Confirmar (impacta directamente cuantos puntos ve el cliente).
- `litros_acumulados`: sumar.
- Historial (recargas, canjes, movimientos): UNION de ambos, ordenado por fecha y deduplicado por `external_id`/`referencia`.
- Folio: definir cual queda como principal (recomendado: el de la tarjeta fisica/vieja) y conservar el otro como alias en `folios_anteriores[]`, para que futuras busquedas por cualquiera de los dos folios encuentren al cliente.
- `es_energy_club`: true si cualquiera de los dos lo era.
- Nivel (`loyalty_group`): recalcular segun puntos/litros consolidados, o conservar el mayor.

Validaciones:
- `422` si `base_contact_id == mergee_contact_id` (no fusionar consigo mismo).
- `404` si alguno no existe.
- DEFINIR: que pasa si alguno tiene transacciones pendientes o saldo de credito activo (posible bloqueo -> `409`).

Respuesta (200): el cliente superviviente consolidado (campos de #13) + `puntos_disponibles` combinados + `folios_anteriores[]` + resumen `{ recargas_fusionadas, canjes_fusionados, puntos_sumados }`.

Efectos / auditoria:
- El `mergee` se elimina/inactiva; su historial y relaciones se reasignan al base.
- Operacion IRREVERSIBLE -> registrar auditoria (quien, cuando, folios involucrados, puntos antes/despues).

Decision clave (fuente de verdad): la consolidacion de puntos e historial DEBE ejecutarse/persistirse en BD (ahi viven los saldos). DEFINIR si el CRM llama un endpoint de merge de BD, o si el CRM fusiona su lado y dispara la consolidacion en BD. Si el merge ocurre solo en el CRM y BD sigue con dos registros, la proxima sincronizacion los vuelve a separar.

---

## Estado actual vs. lo que se pide

- Endpoints 1-3 (empresas), 4 (b2c dashboard), 9-11 (flotillas), 13-15 (Energy Club): el CRM YA los tiene construidos, pero leyendo de tablas propias con datos mock/seed. Lo que se pide al back es la FUENTE real (los mismos campos) para reemplazar el mock.
- Endpoints 5-8 (cliente + recargas + canjes): hoy el CRM lee de `additional_attributes` sembrado; se necesita el feed real por cliente.
- Punto 12 (antifraude): se necesita el dato `capturado_por` en cada recarga (hoy no existe en la fuente).

## Pendiente de definir con el back (afecta campos de arriba)
- Calculo de adeudo (afecta `saldo_pendiente` / `dias_vencido`).
- Productos de aditivos y su base de comision.
- Costo para el calculo de margen.
- Feed incremental de transacciones (para no re-jalar todo): parametro `desde` / `updated_since`.
- Confirmar `capturado_por` / despachador por transaccion (antifraude).

(Ver tambien el contrato de endpoints ya documentado en `docs/respuestas-cistem/estructura-endpoints-final.md`.)
