# Especificación de Endpoints — Estructura Final (Request / Response)

Documento para el equipo de desarrollo de CISTEM. Contiene la **estructura final (request y response)** de los endpoints cuyos puntos ya quedaron definidos, para iniciar el análisis técnico. Los pocos campos aún pendientes se marcan explícitamente como **[PENDIENTE]** y se completarán en una actualización; no bloquean el inicio del análisis del resto.

Alcance de esta entrega: **Flotillas B2B** y **reportes administrativos**. Las ventas de piso (B2C) se abordarán en un documento posterior.

---

## Convenciones generales

- **Formato:** JSON, UTF-8.
- **Fechas:** ISO-8601 con offset horario (operación en America/Hermosillo, UTC-7). Ejemplo: `2026-07-08T14:52:31-07:00`.
- **Moneda:** MXN. Volumen en **litros** (3 decimales); precio unitario en $/L.
- **Identificadores:** numéricos, conforme a lo propuesto por CISTEM (`ticket_id`, `cliente_id`, `estacion_id`, `vehiculo_id`).
- **Consulta incremental:** los endpoints de alto volumen aceptan `updated_since` (fecha de última modificación) y paginación por `cursor` + `limit`.
- **Autenticación y ambiente de pruebas (sandbox):** por definir en conjunto (API key u OAuth2, credenciales separadas para pruebas y producción).

## Nota sobre el concepto de "colaborador"

CISTEM no expone un identificador de chofer/persona; la carga se relaciona con el **vehículo** ("nombre del vehículo"). El CRM administra a la persona (colaborador) y la **mapea internamente** a partir del vehículo y/o el código de credencial. Por lo tanto, **los endpoints no incluyen `colaborador_id`**: el enlace operativo es `vehiculo` + `credencial_codigo`.

---

# Parte 1 — Sincronización (Flotillas B2B)

## 1. Clientes (empresa + crédito, consolidado)

Consolida la ficha del cliente (identidad + datos fiscales) con su crédito, en un solo recurso (según lo acordado para evitar duplicidad).

**Request**
```
GET /clientes                      # catálogo completo, paginado
GET /clientes/{cliente_id}         # detalle de un cliente
Parámetros (listado): updated_since, cursor, limit
```

**Response (detalle)**
```json
{
  "cliente_id": 87,
  "razon_social": "Transportes del Norte SA de CV",
  "rfc": "TNO120315AB1",
  "modalidad": "credito",
  "estatus": "activo",
  "credito": {
    "linea_credito": 200000.00,
    "saldo_disponible": 143210.50,
    "adeudo_actual": null,
    "saldo_monedero": null,
    "consumo_mes_litros": 3420.0,
    "consumo_mes_importe": 78450.00,
    "moneda": "MXN"
  },
  "actualizado_en": "2026-07-08T20:00:00-07:00"
}
```
**Notas**
- `modalidad`: `credito` | `debito`.
- Para clientes de **débito** se llena `saldo_monedero` y no aplican `linea_credito` / `adeudo_actual`.
- `adeudo_actual`: **[PENDIENTE]** — se define el criterio de cálculo (Energy).
- El filtrado por RFC u otro criterio lo realiza el sistema consumidor (el endpoint entrega el catálogo).

## 2. Transacciones (consumos de flotilla)

**Request**
```
GET /transacciones
Parámetros: updated_since (ISO-8601), cursor, limit,
            estacion_id (opcional), cliente_id (opcional)
```

**Response**
```json
{
  "data": [
    {
      "ticket_id": 1923,
      "estacion_id": 14,
      "cliente_id": 87,
      "vehiculo": "T-07 / ABC-12-34",
      "credencial_codigo": "7501031311309",
      "producto": "MAGNA",
      "litros": 45.320,
      "precio_por_litro": 23.19,
      "total": 1051.47,
      "moneda": "MXN",
      "metodo_pago": "credito",
      "estatus": "confirmada",
      "fecha": "2026-07-08T14:52:31-07:00",
      "actualizado_en": "2026-07-08T14:52:40-07:00"
    }
  ],
  "next_cursor": "eyJvZmZzZXQiOjUwMH0",
  "has_more": true
}
```
**Notas**
- `ticket_id` (TicketID) es la **llave única e idempotente** de la carga.
- Sin `colaborador_id`: el enlace es `vehiculo` (nombre/identificación) + `credencial_codigo`.
- `metodo_pago`: `credito` | `debito`.
- `estatus`: `confirmada` | `cancelada` | `reversada`.
- `actualizado_en` = última modificación (base del `updated_since` para sincronización incremental).

## 3. Vehículos

**Request**
```
GET /clientes/{cliente_id}/vehiculos
```

**Response**
```json
{
  "data": [
    {
      "vehiculo_id": 221,
      "nombre": "T-07 / ABC-12-34",
      "placa": "ABC-12-34",
      "economico": "U-07",
      "tipo": "tractocamion",
      "productos_autorizados": ["MAGNA", "DIESEL"],
      "odometro_ultimo": 84210,
      "estatus": "activo"
    }
  ]
}
```
**Notas**
- `nombre` es el identificador del vehículo que aparece en las transacciones (campo clave para el enlace).
- `tipo`: clasificación de la unidad (opcional; si en CISTEM corresponde a "identificación", se entrega ese valor).
- `productos_autorizados`: arreglo de productos permitidos para la unidad.

## 4. Estaciones

**Request**
```
GET /estaciones          # opcional: updated_since
```

**Response**
```json
{
  "data": [
    {
      "estacion_id": 14,
      "codigo": "014",
      "nombre": "Energy Centro",
      "direccion": { "calle": "Blvd. Rodríguez 123", "colonia": "Centro", "municipio": "Hermosillo", "estado": "Sonora", "cp": "83000" },
      "geo": { "lat": 29.0729, "lng": -110.9559 },
      "productos": ["MAGNA", "PREMIUM", "DIESEL"],
      "estatus": "activa"
    }
  ]
}
```

## 5. Productos

**Request**
```
GET /productos
```

**Response**
```json
{ "data": [ { "clave": "MAGNA", "nombre": "Regular" }, { "clave": "PREMIUM", "nombre": "Premium" }, { "clave": "DIESEL", "nombre": "Diésel" } ] }
```

---

# Parte 2 — Reportes (Administrativo)

## A. Flujo Vehicular (resumen por hora)

**Request**
```
GET /reportes/flujo-vehicular
Parámetros: estacion_id, fecha_desde, fecha_hasta
```

**Response** — una fila por hora (no venta por venta)
```json
{
  "estacion_id": 14,
  "rango": { "desde": "2026-07-01", "hasta": "2026-07-07" },
  "por_hora": [
    { "hora": "07:00", "cargas": 142, "litros": 3820.5, "importe": 88650.20 },
    { "hora": "08:00", "cargas": 168, "litros": 4510.0, "importe": 104580.00 }
  ]
}
```
**Notas:** el cálculo de "hora pico" lo hace el sistema consumidor a partir de las tres métricas (`cargas`, `litros`, `importe`). El periodo es un rango de fechas parametrizable.

## B. Indicadores Operativos

**Request**
```
GET /reportes/indicadores-operativos
Parámetros: estacion_id, periodo
```

**Response**
```json
{ "estacion_id": 14, "periodo": "2026-W27",
  "litros": { "MAGNA": 210500.0, "PREMIUM": 48300.0, "DIESEL": 91200.0, "total": 350000.0 },
  "venta_total": 8120000.00 }
```

## D. Comparativo Mensual

**Request**
```
GET /reportes/comparativo-mensual
Parámetros: cliente_id, mes   (formato YYYY-MM)
```

**Response** — valores del mes actual y anterior (el % de variación lo calcula el consumidor)
```json
{
  "cliente_id": 87,
  "mes_actual":   { "periodo": "2026-06", "litros": 3420.0, "importe": 78450.00 },
  "mes_anterior": { "periodo": "2026-05", "litros": 3105.0, "importe": 71200.00 }
}
```
**Notas:** por ahora solo se requiere el comparativo de litros e importe; sin indicadores adicionales.

## F. Facturas por Fecha

**Request**
```
GET /reportes/facturas
Parámetros: fecha_desde, fecha_hasta, cliente_id (opcional), cursor, limit
```

**Response**
```json
{
  "data": [
    {
      "serie": "A",
      "folio": "88123",
      "cliente_id": 87,
      "fecha": "2026-06-03",
      "subtotal": 4520.00,
      "iva": 723.20,
      "total": 5243.20,
      "uuid_cfdi": "3F2504E0-4F89-11D3-9A0C-0305E82C3301"
    }
  ],
  "next_cursor": null,
  "has_more": false
}
```
**Notas**
- `folio` se entrega como **Serie + Folio**.
- Con `cliente_id` filtra por empresa; sin él, todas las del periodo (paginado).
- `uuid_cfdi`: informativo/deseable (no obligatorio).

## G. Consumos de Tarjeta por Estación

Es la **misma fuente de datos del endpoint de Transacciones (Parte 1, punto 2)** — no es un endpoint distinto. Corresponde a las mismas cargas de flotilla, pero consultadas en **modo reporte**: filtradas por estación y fecha en lugar de por `updated_since`.

**Request (mismo endpoint, modo reporte)**
```
GET /transacciones
Parámetros: estacion_id, fecha_desde, fecha_hasta
```

La respuesta es la misma estructura de **Transacciones** (ver Parte 1, punto 2). El sistema consumidor toma de ahí los campos que necesita para el reporte de consumos/débitos: `ticket_id`, `cliente_id`, `credencial_codigo`, `vehiculo`, `producto`, `litros`, `total`, `metodo_pago`, `fecha`.

**Recomendación:** exponer **un solo endpoint** con dos modos de consulta — sincronización (`updated_since` + `cursor`) y reporte (`estacion_id` + rango de fechas). Si a CISTEM le resulta más práctico exponer el reporte existente por separado, también funciona; lo relevante es que la fuente es la misma. Aplica a ambas modalidades (`credito` y `debito`); el enlace es `vehiculo` + `credencial_codigo` (sin `colaborador_id`).

## H. Catálogo de Clientes

Es el **mismo recurso de la Parte 1 (`GET /clientes`)**. CISTEM entrega el catálogo completo (paginado) y el **filtrado por RFC u otro criterio lo realiza el sistema consumidor**. Confirmado conforme a su observación.

---

# Pendientes por definir (Energy)

No bloquean el análisis técnico de lo anterior; se completarán en una actualización:

1. **Crédito → `adeudo_actual`**: criterio de cálculo.
2. **Reporte C. Venta de Aditivos**: productos considerados y base de cálculo de comisión.
3. **Reporte I. Ganancia por Precio**: definición del costo a utilizar para el margen.

# Preguntas abiertas a CISTEM

1. **Cancelaciones / reversas:** cuando una carga se cancela o revierte, ¿se refleja como un **registro nuevo** o como un **cambio de estatus** con su `actualizado_en`? (para el manejo de sincronización incremental).
2. **Convenciones técnicas:** esquema de autenticación, disponibilidad de **sandbox**, y de ser posible **webhooks** además de la consulta (pull).

---

Con esta estructura, el equipo de desarrollo de CISTEM puede iniciar el análisis técnico de los endpoints definidos. Quedamos atentos a sus comentarios.
