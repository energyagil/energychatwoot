# Energy B2B — Análisis de entidades y especificación de endpoints

> Documento de trabajo para (a) definir el modelo de datos B2B en el CRM y (b) especificar los endpoints que le pediremos al equipo de **CISTEM** (el sistema gasolinero).
>
> ** Enfoque corregido (v2):** **CISTEM es el sistema de registro / fuente de verdad.** Ya tiene TODO registrado (empresas, estaciones, colaboradores, cargas, crédito). El CRM **NO crea la data primaria**: la **LEE** de CISTEM y le da orden y forma comercial (pipeline, segmentación, WhatsApp, dashboards). Por eso lo que pedimos a CISTEM son sobre todo **endpoints de LECTURA**; las acciones de escritura desde el CRM (crear/actualizar) son opcionales/segunda fase, pero el alta oficial siempre vive en CISTEM.
> En todo este documento, donde antes decía "gasolinero / creamos / push", léase con este enfoque. **Este documento es 100% con propósito de CRM.**
>
> Granularidad de almacenamiento en el CRM = **transacción por transacción** (máximo detalle) + agregados diarios derivados.

---

## 0. Contexto

- El CRM (fork de Chatwoot "Energy") hoy modela la empresa "a la B2C": `companies` mínima + datos de negocio como **atributos custom del contacto** (RFC, Razón Social, Segmento, Litros Acumulados, Nº de Estaciones, etc.) y un módulo comercial de **pipeline/oportunidades**.
- En el **CRM** no existen aún como tablas propias: `estaciones`, `colaboradores`, `credenciales/tarjetas`, `transacciones de carga`, ni `snapshots` diarios. **En CISTEM sí existen** (es su system of record). El CRM las va a **reflejar** (leer de CISTEM) y modelar localmente para darles uso comercial.
- Objetivo: construir, a la par del CRM, un **servicio de sincronización** que consulta constantemente los endpoints **de lectura de CISTEM** y, al cierre del día, deja en la BD del CRM un **snapshot inmutable y reconciliado** por empresa/estación, respaldado por el detalle transaccional.

---

## 1. Principios de diseño (aplican a TODO)

1. **IDs de correlación.** Cada entidad que exista en ambos sistemas guarda dos IDs: `id` (CRM) y `external_id` (**el ID de CISTEM, que es la clave primaria de negocio**). Nunca asumir que coinciden. Todo endpoint de lectura debe **exponer el `external_id`** de CISTEM; si hubiera endpoints de escritura, deben devolverlo también.
2. **Idempotencia.** Toda transacción tiene un `external_id` único e inmutable. La ingesta es *upsert* por ese id → reingerir el mismo día no duplica.
3. **Incremental.** Los endpoints de lectura de alto volumen (transacciones) soportan `updated_since` (o cursor) para jalar solo lo nuevo/cambiado. Nada de "trae todo" cada vez.
4. **Zona horaria explícita.** El "cierre del día" depende de la TZ de operación. Se asume **America/Hermosillo (UTC-7, sin horario de verano)** salvo que se indique otra. Todo timestamp viaja en **ISO-8601 con offset** (`2026-07-08T23:14:05-07:00`).
5. **Moneda.** Montos en **MXN**, con `currency` explícito y decimales (no centavos enteros salvo que ellos lo manejen así — a confirmar).
6. **Unidades.** Volumen en **litros** con 3 decimales; precio unitario `$/L`.
7. **Inmutabilidad del snapshot.** Una vez cerrado y reconciliado un día, su snapshot no se re-sobrescribe silenciosamente; las correcciones tardías generan un ajuste marcado (`reconciled_at`, `revision`).
8. **Multi-tenant.** Todo cuelga de `account_id` (Chatwoot) y, donde aplica, de `company_id`.

---

## 2. Mapa de entidades

```
CISTEM (system of record — YA tiene todo)
 ├── Empresa (EMPRESA)                      [CISTEM = fuente → CRM lee]
 │     ├── Colaborador (COLABORADOR)        [CISTEM = fuente → CRM lee]
 │     │     └── Credencial (TARJETA/QR)    [CISTEM emite el código → CRM lee]
 │     │     └── Vehículo (opcional)
 │     └── Crédito / Consumo                 [CISTEM = fuente → CRM lee — ¿existe? confirmar]
 ├── Estación (ESTACIÓN)                     [CISTEM = fuente → CRM lee catálogo]
 └── Carga (TRANSACCIÓN)                     [CISTEM = fuente → CRM ingesta incremental]

CRM (capa comercial encima de la data de CISTEM)
 ├── refleja/lee todo lo anterior (con external_id de CISTEM)
 ├── Opportunity / Pipeline (ya existe)      [propio del CRM]
 └── StationDailySnapshot (INFORME DIARIO)   [derivado en CRM al cierre del día]
       agregado por: empresa × estación × producto × día
```

**Dirección del dato (enfoque v2 — CISTEM = fuente de verdad):**
| Entidad | Fuente de verdad | Flujo |
|---|---|---|
| Empresa | **CISTEM** | CISTEM → (GET) CRM |
| Colaborador | **CISTEM** | CISTEM → (GET) CRM |
| Credencial (tarjeta/QR) | **CISTEM** (emite el código) | CISTEM → (GET) CRM; *(opcional)* CRM → (POST) pide emisión |
| Vehículo | **CISTEM** | CISTEM → (GET) CRM |
| Estación | **CISTEM** | CISTEM → (GET) CRM |
| Transacción de carga | **CISTEM** | CISTEM → (GET incremental) CRM |
| Crédito / consumo B2B | **CISTEM** *(a confirmar si lo exponen)* | CISTEM → (GET) CRM |
| Snapshot diario | CRM (derivado) | interno CRM |
| Pipeline / oportunidades | CRM | interno CRM |

> *Acciones de escritura desde el CRM (crear/actualizar colaborador, pedir emisión de credencial) son **opcionales / 2ª fase**. El alta oficial vive en CISTEM.*

---

## 3. Entidades — datos completos

### 3.1 Empresa (Company)

Hoy `companies` solo tiene `name/domain/description`. Se propone enriquecer con datos **fiscales**, **comerciales** y de **programa**.

**Fiscales / legales**
| Campo | Tipo | Notas |
|---|---|---|
| `razon_social` | string | Nombre fiscal completo |
| `nombre_comercial` | string | Marca / nombre corto |
| `rfc` | string(13) | Validar formato SAT |
| `regimen_fiscal` | string | Clave régimen SAT (c_RegimenFiscal) |
| `uso_cfdi` | string | Clave uso CFDI por defecto |
| `codigo_postal_fiscal` | string(5) | Domicilio fiscal (CFDI 4.0) |
| `direccion_fiscal` | objeto | calle, número, colonia, municipio, estado, cp, país |
| `email_facturacion` | string | Recepción de CFDI |

**Comerciales / relación**
| Campo | Tipo | Notas |
|---|---|---|
| `segmento` | enum | (ya existe como atributo) p.ej. flotilla chica/mediana/corporativo/gobierno |
| `tipo_cliente` | enum | crédito / prepago / contado |
| `ejecutivo_asignado_id` | FK user | KAM/ejecutivo de cuenta (hoy texto "Ejecutivo") |
| `estatus_cliente` | enum | prospecto / activo / suspendido / baja |
| `fecha_alta` | date | |
| `opt_in_whatsapp` | bool | (ya existe) |

**Programa de combustible**
| Campo | Tipo | Notas |
|---|---|---|
| `modalidad_pago` | enum | **prepago** (monedero) / **crédito** (línea) |
| `linea_credito` | decimal | Si crédito |
| `saldo_prepago` | decimal | Si prepago (se refresca del gasolinero) |
| `dias_credito` | int | Plazo |
| `limite_diario_empresa` | decimal | Tope $/litros por día (opcional) |
| `productos_permitidos` | array | Magna/Premium/Diésel permitidos |
| `num_estaciones` | int (derivado) | # estaciones donde ha operado (hoy atributo) |
| `litros_acumulados` | decimal (derivado) | (hoy atributo) |
| `volumen_mensual` | decimal (derivado) | (hoy atributo) |

**Correlación:** `external_company_id` (id en el gasolinero, devuelto al crearla).

---

### 3.2 Estación (Station)

Catálogo que **pedimos por GET** al gasolinero. El CRM solo lo cachea/lee.

| Campo | Tipo | Notas |
|---|---|---|
| `external_id` | string | ID de la estación en el gasolinero (clave) |
| `codigo` | string | Nº de estación / clave interna |
| `nombre` | string | Nombre comercial de la estación |
| `permiso_cre` | string | Permiso CRE (regulatorio MX) |
| `razon_social_estacion` | string | Quién opera la franquicia |
| `direccion` | objeto | calle, colonia, municipio, estado, cp |
| `geo` | {lat, lng} | Para mapa/dashboard |
| `zona` / `region` | string | Agrupación comercial |
| `productos` | array | Productos que despacha (Magna/Premium/Diésel) |
| `num_dispensarios` / `posiciones` | int | Opcional (capacidad) |
| `estatus` | enum | activa / inactiva |
| `timezone` | string | TZ de operación de la estación |
| `updated_at` | datetime | Para sync incremental del catálogo |

---

### 3.3 Colaborador (Collaborator)

Persona **dentro de una empresa** que carga combustible. **CRM lo crea** y lo empuja al gasolinero.

| Campo | Tipo | Notas |
|---|---|---|
| `company_id` | FK | Empresa a la que pertenece |
| `nombre`, `apellidos` | string | |
| `puesto` / `rol` | string | chofer, operador, admin de flotilla |
| `identificador_interno` | string | Nº de empleado (opcional) |
| `telefono` | string | Para entrega de QR por WhatsApp |
| `email` | string | Opcional |
| `estatus` | enum | activo / suspendido / baja |
| `limite_por_carga` | decimal | Tope $/litros por transacción (opcional) |
| `limite_diario` | decimal | Tope diario (opcional) |
| `productos_permitidos` | array | Subconjunto de los de la empresa |
| `estaciones_permitidas` | array | Restricción geográfica (opcional) |
| `external_collaborator_id` | string | ID en el gasolinero (devuelto al crear) |

---

### 3.4 Credencial — Tarjeta / QR (Credential)

Lo que se **escanea** en la isla. Un colaborador puede tener 1..N (reposición por robo/extravío).

| Campo | Tipo | Notas |
|---|---|---|
| `collaborator_id` | FK | Dueño |
| `tipo` | enum | `barcode` (tarjeta física) / `qr` (digital) |
| `codigo` | string | El valor que se escanea (**lo emite el gasolinero**) |
| `payload_qr` | string | Contenido a codificar en el QR (si aplica) |
| `estatus` | enum | activa / bloqueada / revocada / vencida |
| `emitida_en` | datetime | |
| `vence_en` | date | Opcional |
| `motivo_bloqueo` | string | robo/extravío/baja |
| `external_credential_id` | string | ID en el gasolinero |

> **Barcode vs QR = mismo endpoint.** Se pide *emitir credencial para colaborador X*; el gasolinero devuelve `codigo` (+ `payload_qr`). El CRM decide renderizarlo como tarjeta o como QR y entregarlo por WhatsApp.

---

### 3.5 Vehículo (Vehicle) — opcional pero recomendado

Si la carga se liga a una unidad de la flotilla.

| Campo | Tipo | Notas |
|---|---|---|
| `company_id` | FK | |
| `placa` | string | |
| `economico` | string | Nº económico interno |
| `tipo` | enum | auto/camioneta/tractocamión… |
| `producto_default` | enum | Combustible que usa |
| `odometro_ultimo` | int | Si el POS captura kilometraje |
| `external_vehicle_id` | string | |

---

### 3.6 Transacción de carga (FuelTransaction) — **el feed principal**

Cada evento de despacho. Es lo que jalamos incrementalmente y guardamos al detalle.

| Campo | Tipo | Notas |
|---|---|---|
| `external_id` | string | **Clave idempotente** (folio/ticket único del gasolinero) |
| `station_external_id` | string | Estación donde ocurrió |
| `company_external_id` | string | Empresa atribuida |
| `collaborator_external_id` | string | Quién cargó |
| `credential_codigo` | string | Credencial escaneada |
| `vehicle_external_id` | string | Opcional |
| `dispensario` / `posicion` | string | Bomba/manguera |
| `producto` | enum | Magna / Premium / Diésel (+ clave interna) |
| `litros` | decimal(.,3) | Volumen |
| `precio_unitario` | decimal | $/L al momento |
| `importe` | decimal | Total MXN |
| `metodo` | enum | prepago / crédito |
| `folio_ticket` | string | Folio impreso |
| `cfdi_uuid` | string | Si ya se facturó (opcional) |
| `odometro` | int | Opcional |
| `ocurrido_en` | datetime (offset) | **Timestamp real de la carga** |
| `turno` / `shift_id` | string | Turno operativo (opcional) |
| `operador_estacion` | string | Despachador (opcional) |
| `estatus` | enum | confirmada / cancelada / reversada |
| `updated_at` | datetime | Para incremental + captar cancelaciones tardías |

---

### 3.7 Informe / Snapshot diario (StationDailySnapshot) — **derivado en el CRM**

Agregado inmutable que se calcula al cierre del día a partir de las transacciones. Es lo que alimenta dashboards y tendencias sin recorrer millones de filas.

**Granularidad:** una fila por `company × station × producto × fecha` (y un rollup por `company × fecha`).

| Campo | Tipo | Notas |
|---|---|---|
| `fecha` | date | Día de operación (en TZ de la estación) |
| `company_id` | FK | |
| `station_id` | FK | |
| `producto` | enum | |
| `num_transacciones` | int | |
| `litros_total` | decimal | |
| `importe_total` | decimal | |
| `precio_promedio` | decimal | Ponderado por litros |
| `num_colaboradores_activos` | int | Distintos que cargaron |
| `ticket_promedio` | decimal | importe/num_transacciones |
| `primera_carga_en` / `ultima_carga_en` | datetime | |
| `reconciled_at` | datetime | Cuándo se dio por cerrado/reconciliado |
| `revision` | int | Sube si hubo ajuste por transacción tardía |
| `source_hash` | string | Checksum del set de transacciones (detección de cambios) |

---

## 4. Endpoints que pedimos al equipo gasolinero

### 4.1 Convenciones (transversales — pedirlas explícitamente)

- **Auth:** OAuth2 *client_credentials* (recomendado) o API key por header `Authorization`. Un secreto por ambiente (sandbox/prod).
- **Base URL** separada para **sandbox** y **producción**.
- **Formato:** JSON. `Content-Type: application/json`. UTF-8.
- **Paginación:** cursor (`?cursor=…&limit=…`) preferido sobre offset, para feeds grandes. Respuesta incluye `next_cursor`.
- **Incremental:** `?updated_since=<ISO8601>` en transacciones y catálogos.
- **Idempotencia (en escritura):** aceptar header `Idempotency-Key` para POSTs.
- **Errores:** HTTP estándar + cuerpo `{ "error": { "code", "message", "details" } }`. Códigos estables.
- **Rate limits:** documentar límite y devolver `429` + `Retry-After`.
- **Reloj/TZ:** todos los timestamps con offset. Documentar TZ de cada estación.
- **(Ideal) Webhooks:** además del pull, poder registrar un webhook `transaction.created / transaction.updated` para bajar latencia. El pull sigue siendo el respaldo/reconciliación.

### 4.2 Lectura (PULL) — lo que consume el servicio de sync

| Método | Endpoint | Propósito | Params clave |
|---|---|---|---|
| GET | `/v1/stations` | Catálogo de estaciones | `updated_since`, `cursor`, `limit` |
| GET | `/v1/products` | Catálogo de productos/combustibles + claves | — |
| GET | `/v1/transactions` | **Feed de cargas** (core) | `updated_since` **o** `from`/`to`, `station_id?`, `company_id?`, `cursor`, `limit` |
| GET | `/v1/transactions/{external_id}` | Detalle/estatus de una carga | — |
| GET | `/v1/companies/{external_id}/balance` | Saldo prepago / crédito disponible | — |
| GET | `/v1/companies/{external_id}/statement` | Estado de cuenta por rango (opcional) | `from`,`to` |

**Ejemplo — feed de transacciones (respuesta):**
```json
{
  "data": [
    {
      "external_id": "TXN-2026-07-08-0001923",
      "station_external_id": "EST-014",
      "company_external_id": "CIA-0087",
      "collaborator_external_id": "COL-1042",
      "credential_codigo": "7501031311309",
      "vehicle_external_id": "VEH-221",
      "producto": { "clave": "MAGNA", "nombre": "Regular" },
      "dispensario": "3", "posicion": "B",
      "litros": 45.320,
      "precio_unitario": 23.19,
      "importe": 1051.47,
      "currency": "MXN",
      "metodo": "prepago",
      "folio_ticket": "A-88123",
      "cfdi_uuid": null,
      "odometro": 84210,
      "turno": "T2",
      "estatus": "confirmada",
      "ocurrido_en": "2026-07-08T14:52:31-07:00",
      "updated_at": "2026-07-08T14:52:40-07:00"
    }
  ],
  "next_cursor": "eyJvZmZzZXQiOjUwMH0",
  "has_more": true
}
```

### 4.3 Escritura (CREATE) — CRM → gasolinero

| Método | Endpoint | Propósito | Devuelve |
|---|---|---|---|
| POST | `/v1/companies` | Alta de empresa en el programa | `external_company_id` |
| PATCH | `/v1/companies/{id}` | Actualizar / suspender empresa | — |
| POST | `/v1/companies/{id}/collaborators` | **Alta de colaborador** | `external_collaborator_id` |
| PATCH | `/v1/collaborators/{id}` | Actualizar / suspender / baja | — |
| POST | `/v1/collaborators/{id}/credentials` | **Emitir credencial (tarjeta/QR)** | `codigo`, `payload_qr`, `external_credential_id` |
| POST | `/v1/credentials/{id}/block` | Bloquear (robo/extravío) | — |
| POST | `/v1/collaborators/{id}/limits` | Fijar límites de consumo | — |
| POST | `/v1/companies/{id}/vehicles` | Alta de vehículo (si aplica) | `external_vehicle_id` |
| POST | `/v1/companies/{id}/topup` | Recarga de monedero prepago (si aplica) | saldo nuevo |

**Ejemplo — alta de colaborador (request):**
```json
{
  "nombre": "Juan",
  "apellidos": "Pérez López",
  "puesto": "chofer",
  "identificador_interno": "EMP-2231",
  "telefono": "+526621234567",
  "productos_permitidos": ["MAGNA", "DIESEL"],
  "limite_por_carga": 1500.00,
  "limite_diario": 3000.00,
  "estaciones_permitidas": ["EST-014", "EST-020"]
}
```
**Respuesta:**
```json
{
  "external_collaborator_id": "COL-1042",
  "estatus": "activo",
  "created_at": "2026-07-08T15:00:00-07:00"
}
```

**Ejemplo — emitir credencial QR (request → response):**
```json
// POST /v1/collaborators/COL-1042/credentials
{ "tipo": "qr" }
// →
{
  "external_credential_id": "CRED-99812",
  "tipo": "qr",
  "codigo": "7501031311309",
  "payload_qr": "ENERGY|COL-1042|7501031311309|v1",
  "estatus": "activa",
  "emitida_en": "2026-07-08T15:01:12-07:00"
}
```
→ El CRM toma `payload_qr`, genera la imagen del QR y la envía por WhatsApp al `telefono` del colaborador. **Sin visita a estación.**

### 4.4 Catálogos de apoyo
- `/v1/products` (claves de combustible)
- Lista de estatus válidos por entidad (para no adivinar enums).

---

## 5. Arquitectura del servicio de sincronización

**Componentes** (puede ser un engine dentro del monolito Rails usando Sidekiq, o un microservicio aparte — recomiendo empezar dentro del CRM con jobs Sidekiq, ya está todo montado):

1. **Poller de transacciones** (cada 5–15 min):
 - Lleva un `cursor` / `last_updated_since` persistido por cuenta.
 - `GET /v1/transactions?updated_since=<cursor>` paginando hasta `has_more=false`.
 - **Upsert** en `energy_fuel_transactions` por `external_id` (idempotente). Capta también cancelaciones/reversas (por `updated_at` + `estatus`).
 - Actualiza el cursor solo al terminar la página con éxito.

2. **Sync de catálogos** (cada hora / diario): estaciones y productos por `updated_since`.

3. **Job de cierre diario (EOD)** — por TZ de estación, ~30–60 min después de medianoche local:
 - Recalcula `energy_station_daily_snapshots` del día que cerró a partir de las transacciones `confirmada`.
 - Marca `reconciled_at`. Guarda `source_hash`.

4. **Reconciliación de días previos** (diario): re-jala los últimos N días (p.ej. 3) por si llegaron cargas/cancelaciones tardías; si cambió `source_hash`, regenera el snapshot y sube `revision`.

5. **Push de altas** (event-driven): al crear/actualizar empresa/colaborador/credencial en el CRM → job que hace el POST al gasolinero y guarda el `external_id`. Con reintentos + `Idempotency-Key`.

6. **Observabilidad:** tabla de `sync_runs` (inicio, fin, filas, errores, cursor), alertas si un poll falla o si un día no cerró.

**Por qué transacción-por-transacción + snapshot:** el detalle da auditoría y flexibilidad (facturación, disputas, límites); el snapshot da velocidad para dashboards y evita recomputar. Si el volumen creciera demasiado, se particiona `energy_fuel_transactions` por mes y se archiva frío.

---

## 6. Cambios propuestos en la BD del CRM (nuevas tablas)

> Prefijo `energy_` para no chocar con Chatwoot. Todo con `account_id`.

- `energy_stations` — catálogo (cache del gasolinero) + `external_id` único.
- `energy_collaborators` — `company_id`, datos, límites, `external_id`.
- `energy_credentials` — `collaborator_id`, tipo, código, estatus, `external_id`.
- `energy_vehicles` — `company_id`, placa/económico, `external_id` (opcional).
- `energy_fuel_transactions` — el detalle; `external_id` único; FKs *lógicas* por `external_id` resueltas a FKs internas cuando se puede.
- `energy_station_daily_snapshots` — agregados por company×station×producto×día.
- **Enriquecer `companies`** con los campos fiscales/programa (o mantenerlos como `custom_attributes` de company si se prefiere no migrar el esquema aún).
- `energy_sync_runs` — bitácora de sincronizaciones.

(La migración concreta se define cuando cerremos el contrato de endpoints, para que los campos embonen 1:1.)

---

## 7. Preguntas abiertas para el equipo gasolinero

1. ¿Ellos ya tienen registro propio de empresas/colaboradores, o el CRM será el único origen? (define si los POST "crean" o "vinculan").
2. ¿La credencial (código de barras) es un valor que **ellos** generan? ¿Puede entregarse por API sin imprimir tarjeta física? ¿Los escáneres de isla leen **QR (2D)**?
3. ¿Modalidad del programa: **prepago (monedero)**, **crédito**, o ambas? ¿Exponen **saldo** por API?
4. ¿Qué identifica la carga en el POS: la **credencial**, la **placa/vehículo**, o ambas?
5. ¿Nivel de detalle disponible por transacción? (¿traen dispensario, turno, operador, odómetro, CFDI?)
6. ¿Volumen esperado de transacciones/día? (dimensiona poll vs webhook y retención).
7. ¿Ofrecen **webhooks** o solo pull?
8. ¿Manejan **cancelaciones/reversas**? ¿Cómo se reflejan (nuevo registro vs `estatus`)?
9. **Zona horaria** de operación y momento de "corte" del día.
10. ¿Ambiente **sandbox** con datos de prueba?

---

## 8. MVP (orden sugerido)

1. `GET /v1/stations` + `GET /v1/products` → sembrar catálogos en el CRM.
2. `GET /v1/transactions` incremental → ingesta transaccional idempotente.
3. Job EOD → snapshots diarios + dashboard.
4. `POST /companies` y `POST /collaborators` + `POST /credentials` (QR por WhatsApp).
5. Reconciliación + saldos + webhooks (fase 2).

---

# ANEXO A — Reconciliación con el código existente (mapa del repo)

> Añadido tras mapear el código real. **Cambia el enfoque de "greenfield puro" a "formalizar lo que ya existe".** Hay más construido de lo que la BD sugería a primera vista.

## A.1 Lo que YA existe (y no hay que reinventar)

**Track B2C (Company + Contacts + B2C Dashboard) — ya operativo:**
- **Colaborador ≈ Contact ligado a Company.** `Company has_many :contacts`. El "colaborador" hoy es un **contacto** con `company_id` y datos en `additional_attributes` (JSONB): `vehiculo_modelo/anio/placa`, `estacion_favorita`, `optin_whatsapp`, `postal_code`, `city`.
- **La transacción/carga YA existe, pero embebida en el contacto.** `contact.additional_attributes.recargas[]` es un arreglo de cargas con estos campos:
 `fecha, estacion, tipo_combustible, litros, total, precio_por_litro, metodo_pago`.
- **Lealtad:** `loyalty_group` (Oro/Plata/Bronce), `litros_acumulados`, `puntos_emitidos`, `puntos_canjeados`, `segmento` (Frecuente/Ocasional/Nuevo), `ultima_recarga`, `productos_canjeados[]` (`fecha, producto, puntos_usados`).
- **Dashboard B2C** (`app/controllers/api/v1/accounts/b2c_dashboard_controller.rb` + `B2cDashboard.vue`): calcula **en memoria** operaciones/lealtad/geografía/retención/tendencias **leyendo `recargas` y `productos_canjeados` de cada contacto**.
- **Company stats** (`companies_controller#stats`): `total_liters`, `total_vehicles`, `most_used_station` — sumados de los `additional_attributes` de los contactos.
- **Pipeline B2B** (oportunidades) con `custom_attributes`: `tipo_de_negocio, ubicacion, litros_mensuales, unidades, empresa_actual, estaciones_interes`.

**Confirmado: NO existe ninguna integración externa / cliente HTTP / job de sync.** El servicio de sincronización es 100% nuevo (greenfield), pero **el modelo de datos destino ya está definido de facto** por `recargas`.

## A.2 Implicaciones para el diseño

1. **El contrato del endpoint de transacciones DEBE mapear a los campos de `recargas`.** Si el gasolinero nos devuelve las cargas con (o mapeables a) `fecha, estacion, tipo_combustible, litros, total, precio_por_litro, metodo_pago`, el dashboard B2C sigue funcionando **sin reescribir nada**.
2. **"Colaborador" no es 100% nuevo:** es un Contact+Company. Decisión a tomar (ver A.4): ¿formalizamos `energy_collaborators` como entidad propia, o seguimos usando Contact y solo agregamos `energy_credentials` + `energy_fuel_transactions` alrededor?
3. **Hoy los consumos se cargan a mano / por import** dentro del JSONB del contacto. El servicio de sync viene a **automatizar ese llenado** desde el gasolinero.
4. **Riesgo del modelo actual:** meter TODAS las cargas dentro de `contact.additional_attributes.recargas` no escala (un contacto con miles de cargas = JSONB gigante, dashboard recomputando en memoria). Por eso la propuesta de tabla `energy_fuel_transactions` sigue siendo correcta — pero con una **estrategia de transición** (A.3).

## A.3 Estrategia de transición (clave para no romper el dashboard)

El servicio de sync, por cada carga nueva del gasolinero, hace **dos cosas**:
- **(a) Fuente de verdad nueva:** *upsert* en `energy_fuel_transactions` (tabla, idempotente por `external_id`). Escalable, auditable.
- **(b) Compatibilidad:** actualiza los agregados que el dashboard ya consume — `litros_acumulados`, `ultima_recarga`, y (fase 1) opcionalmente sigue empujando a `recargas[]` **acotado** (p.ej. últimas N) para no romper la UI actual.

Luego, en fase 2, se **migra el dashboard B2C** para leer de `energy_fuel_transactions` / `energy_station_daily_snapshots` en vez del JSONB, y se deja de escribir en `recargas`. Migración sin downtime.

## A.4 Decisión pendiente: Colaborador como Contact vs entidad propia

| Opción | Pro | Contra |
|---|---|---|
| **Seguir con Contact+Company** | Cero migración; dashboard/company stats intactos; ya hay UI (CompanyContactsTable, CompanyContactFormDialog) | Un colaborador de flotilla no siempre es un "contacto" conversacional; mezcla conceptos; límites/credenciales quedan en JSONB |
| **Entidad `energy_collaborators`** | Modelo B2B limpio (credenciales, límites, vehículos como FKs); escala | Migrar datos de contactos-colaborador; adaptar UI/stats |
| **Híbrido (recomendado)** | Mantener Contact para lo conversacional + `energy_collaborators` que referencia al contacto (`contact_id` opcional) y concentra lo operativo (credencial, límites, vehículo) | Un poco más de plomería |

## A.5 Mapeo de campos: endpoint gasolinero → modelo actual → tabla nueva

| Endpoint gasolinero (`/transactions`) | `recargas[]` actual (contact JSONB) | `energy_fuel_transactions` (propuesto) |
|---|---|---|
| `ocurrido_en` | `fecha` | `ocurrido_en` (datetime+offset) |
| `station_external_id` / nombre | `estacion` | `station_id` (+ `station_external_id`) |
| `producto.clave` | `tipo_combustible` | `producto` |
| `litros` | `litros` | `litros` |
| `importe` | `total` | `importe` |
| `precio_unitario` | `precio_por_litro` | `precio_unitario` |
| `metodo` | `metodo_pago` | `metodo` |
| `collaborator_external_id` | (implícito: el contacto dueño) | `collaborator_id` / `contact_id` |
| `credential_codigo` | — (no existe hoy) | `credential_id` |
| `external_id` (folio único) | — (no existe hoy) | `external_id` (idempotencia) |

> **Pídele al gasolinero exactamente estos campos** (o su equivalente): con eso el track B2C existente se alimenta solo y además ganamos idempotencia (folio único) y credencial (QR), que hoy faltan.

## A.6 Ajuste al MVP

0. **(nuevo) Congelar el contrato de `recargas` como base del JSON de `/transactions`** y pedir además: `external_id` (folio idempotente) + `credential_codigo`.
1–5. (igual que sección 8), pero el paso de ingesta escribe en `energy_fuel_transactions` **y** refresca los agregados que el dashboard B2C ya usa.
