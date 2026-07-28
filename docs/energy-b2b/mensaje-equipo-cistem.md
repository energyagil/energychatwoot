# Solicitud de integración — CRM Energy ↔ CISTEM

**Para:** Equipo de CISTEM
**De:** Equipo CRM Energy
**Asunto:** Necesitamos LEER cierta data que ustedes ya tienen — buscamos su contrapropuesta

---

## 1. Contexto y propósito

Estamos construyendo un **CRM propio** para Energy. Entendemos que **CISTEM ya es el sistema donde se registra todo**: empresas, estaciones, colaboradores, cargas de combustible, etc. **No buscamos duplicar ni reemplazar eso.**

Lo que el CRM hace es ponerle **orden y forma comercial** a esa información: seguimiento de oportunidades, segmentación de clientes, comunicación por WhatsApp, dashboards y reportes. Para eso, el CRM necesita **LEER de CISTEM**, de forma continua y automatizada, la data que ustedes ya administran, y guardarla/reflejarla de nuestro lado (incluido un **resumen diario** al cierre de cada día).

> **Este documento es 100% con propósito de CRM.** Los ejemplos de endpoints y JSON que verás abajo son **ilustrativos** — así imaginamos consumir la data. **No es una imposición:** sabemos que CISTEM tiene su propia estructura. Con base en esto **esperamos su contrapropuesta**: qué de esto ya exponen, con qué campos, y en qué forma.

---

## 2. Lo que necesitamos LEER (por prioridad)

### A. Cargas / consumo de combustible — *lo más importante*

**Qué:** cada carga de combustible, atribuida a una empresa/colaborador.
**Para qué:** es el corazón de la sincronización; de aquí derivamos consumo, dashboards y el resumen diario. Necesitamos poder traer **solo lo nuevo** desde la última consulta (no todo cada vez) y un **identificador único por carga** para no duplicar.

**Ejemplo de cómo nos gustaría leerlo (referencia):**
```
GET /transactions?updated_since=2026-07-08T00:00:00-07:00&cursor=<opcional>&limit=500
```
```json
{
  "data": [
    {
      "folio": "TXN-2026-07-08-0001923",     // identificador ÚNICO de la carga
      "estacion_id": "EST-014",
      "empresa_id": "CIA-0087",
      "colaborador_id": "COL-1042",
      "credencial_codigo": "7501031311309",   // lo que se escanea (barcode/QR)
      "producto": "MAGNA",
      "litros": 45.320,
      "precio_por_litro": 23.19,
      "total": 1051.47,
      "moneda": "MXN",
      "metodo_pago": "credito",                // credito / prepago / contado
      "vehiculo_placa": "ABC-12-34",           // si lo capturan
      "fecha": "2026-07-08T14:52:31-07:00",    // fecha/hora real, con zona horaria
      "estatus": "confirmada",                 // confirmada / cancelada / reversada
      "actualizado_en": "2026-07-08T14:52:40-07:00"
    }
  ],
  "next_cursor": "eyJvZmZzZXQiOjUwMH0",
  "has_more": true
}
```

---

### B. Crédito y consumo de clientes B2B — *pregunta clave: ¿ya existe?*

**Qué:** la posición de **crédito** (línea autorizada, saldo disponible, adeudo/por pagar) y el **consumo acumulado** de cada empresa B2B.
**Para qué:** mostrar en el CRM el estado financiero del cliente (alertas de saldo/crédito, seguimiento de cobranza, salud de la cuenta).

> **Necesitamos confirmar con ustedes:** ¿**ya existe en CISTEM** un lugar/endpoint donde se pueda ver el **crédito** y el **consumo** de los clientes B2B? ¿O eso **no existe todavía**?
> - Si **ya existe** → nos encantaría poder consumirlo (ejemplo abajo).
> - Si **no existe** → nos ayuda saberlo para decidir si lo derivamos nosotros a partir de las cargas, o si es algo a desarrollar.

**Ejemplo (referencia, si existe):**
```
GET /companies/CIA-0087/credit
```
```json
{
  "empresa_id": "CIA-0087",
  "modalidad": "credito",                    // credito / prepago
  "linea_credito": 200000.00,
  "saldo_disponible": 143210.50,
  "adeudo_actual": 56789.50,
  "consumo_mes_actual": 78450.00,
  "moneda": "MXN",
  "actualizado_en": "2026-07-08T20:00:00-07:00"
}
```

---

### C. Empresas (clientes B2B)

**Qué:** el catálogo de empresas que ustedes ya tienen registradas.
**Para qué:** reflejarlas en el CRM y ligarlas a su actividad comercial. Necesitamos su **ID de CISTEM** como llave.

```
GET /companies            (listado, con paginación / updated_since)
GET /companies/{id}       (detalle)
```
```json
{
  "empresa_id": "CIA-0087",
  "razon_social": "Transportes del Norte SA de CV",
  "rfc": "TNO120315AB1",
  "modalidad_pago": "credito",
  "estatus": "activa",
  "actualizado_en": "2026-07-01T09:00:00-07:00"
}
```

---

### D. Colaboradores por empresa

**Qué:** las personas (choferes/operadores) registradas dentro de cada empresa.
**Para qué:** saber quién carga y ligarlo a sus consumos y su credencial.

```
GET /companies/CIA-0087/collaborators
```
```json
{
  "data": [
    {
      "colaborador_id": "COL-1042",
      "nombre": "Juan Pérez López",
      "telefono": "+526621234567",
      "estatus": "activo",
      "credenciales": [ { "codigo": "7501031311309", "tipo": "barcode", "estatus": "activa" } ]
    }
  ]
}
```

---

### E. Vehículos / registro vehicular (por empresa)

**Qué:** el parque vehicular (unidades) que cada empresa de flotilla tiene registrado.
**Para qué:** ligar cada carga a una **unidad** (placa / número económico), controlar consumo y rendimiento por vehículo, y detectar consumos fuera de patrón.

> **A confirmar con ustedes:** ¿CISTEM lleva un **registro vehicular** por empresa (placas / económicos / tipo de unidad), o la carga solo se liga a la credencial del colaborador? Si existe, nos gustaría leerlo.

```
GET /companies/CIA-0087/vehicles
```
```json
{
  "data": [
    {
      "vehiculo_id": "VEH-221",
      "placa": "ABC-12-34",
      "economico": "U-07",
      "tipo": "tractocamion",
      "producto_default": "DIESEL",
      "odometro_ultimo": 84210,
      "estatus": "activo"
    }
  ]
}
```

---

### F. Estaciones y productos

**Qué:** catálogo de estaciones (identidad + ubicación) y de productos/combustibles.
**Para qué:** relacionar cada carga a una estación real y normalizar los nombres de combustible.

```
GET /stations
GET /products
```
```json
// /stations
{ "data": [ { "estacion_id": "EST-014", "nombre": "Energy Centro",
  "direccion": { "municipio": "Hermosillo", "estado": "Sonora", "cp": "83000" },
  "geo": { "lat": 29.0729, "lng": -110.9559 }, "estatus": "activa" } ] }
// /products
{ "data": [ { "clave": "MAGNA", "nombre": "Regular" }, { "clave": "DIESEL", "nombre": "Diésel" } ] }
```

---

## 3. (Opcional / 2ª fase) Acciones desde el CRM

Sabemos que el **alta oficial vive en CISTEM**. Pero, si más adelante fuera posible, nos ayudaría poder **disparar ciertas acciones desde el CRM** para agilizar operación — el registro final seguiría siendo suyo:

- Solicitar el **alta de un colaborador** en una empresa.
- Solicitar la **emisión de una credencial** y que nos devuelvan el **código** — hoy la tarjeta con código de barras se imprime en estación y el colaborador tiene que ir físicamente; si pudiéramos obtener el código por API, generaríamos un **QR** y lo enviaríamos por **WhatsApp**, sin que tenga que trasladarse.
 - Pregunta asociada: ¿sus **escáneres de isla leen QR (2D)** o solo código de barras (1D)?

*(Esto es deseable, no bloqueante. La prioridad es la lectura de la sección 2.)*

---

## 4. Convenciones que nos ayudarían (a confirmar con ustedes)

- **Autenticación:** un esquema tipo API key u OAuth2, con credenciales separadas para **pruebas (sandbox)** y **producción**.
- **Ambiente de pruebas (sandbox)** con datos ficticios.
- **Consulta incremental** en cargas (`updated_since` o un cursor) para traer solo lo nuevo.
- **Paginación** en listados grandes.
- **Fechas con zona horaria** (ISO-8601 con offset, ej. `2026-07-08T14:52:31-07:00`).
- **(Opcional, ideal) Webhooks:** que nos avisen de una carga nueva, en vez de solo consultar nosotros.

---

## 5. Preguntas para afinar el alcance

1. ¿**Crédito y consumo B2B**: ya existe forma de verlo en CISTEM, o no? (sección 2.B — la más importante para nosotros).
2. ¿Qué de esta data **ya exponen por API** y qué tendrían que desarrollar?
3. El identificador de una carga, ¿tiene un **folio único** que podamos usar para no duplicar?
4. ¿Cómo reflejan **cancelaciones/reversas** de una carga? (¿registro nuevo o cambian el estatus?)
5. En el punto de venta, ¿qué identifica la carga: la **credencial**, la **placa/vehículo**, o ambas?
6. ¿El **código de credencial** se puede obtener por API? ¿los escáneres leen **QR (2D)**?
7. ¿Volumen aproximado de cargas por día? (para dimensionar el sync).
8. ¿Ofrecen **webhooks** o solo consulta (pull)?
9. ¿**Zona horaria** de operación y a qué hora consideran el "corte" del día?
10. ¿Tienen un ambiente **sandbox** para pruebas?

---

## 6. Cierre

En resumen: **CISTEM ya tiene la data; nosotros la queremos leer** para darle uso comercial en el CRM. No necesitamos que se ajusten a nuestros ejemplos — **esperamos su contrapropuesta** con la estructura que mejor les funcione, y saber **qué ya existe** (sobre todo lo de crédito/consumo B2B) y qué implicaría desarrollar.

Gracias — quedamos atentos.
