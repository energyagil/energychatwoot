# Endpoints CISTEM para la operación administrativa — Gasolineras Energy

> Solicitud de endpoints al equipo de **CISTEM**, **para el área administrativa** (nóminas, tesorería, contabilidad, ingresos/egresos). *Distinto del documento del CRM, aunque comparten varios endpoints (ver §6).*

---

## 1. Premisa

Los softwares desktop de CISTEM (**CISTEM Flotillas, CISTEMExporta, CISTEM GAS**) hoy permiten **consultar data y exportarla a `.xlsx`**. Eso significa que en su backend **ya ejecutan las consultas** que arman cada reporte.

**Lo que pedimos:** que expongan **esas mismas consultas como endpoints (API)**, para que el equipo administrativo deje de **exportar Excel y copiar/pegar a mano** entre archivos. No pedimos reportes nuevos — pedimos por API **los que ya existen**.

**El problema que resolvemos (de tu operación actual):** el patrón dominante hoy es *consultar módulo → exportar `.xlsx` → copiar/pegar manual a otro Excel → imprimir/firmar/archivar*, sin respaldo digital y sin validaciones (pokayokes). Cada endpoint elimina uno de esos saltos manuales.

> Como con el CRM: los ejemplos de JSON son **ilustrativos**. Esperamos la **contrapropuesta** de CISTEM según cómo tengan su backend.

---

## 2. Alcance — qué es de CISTEM y qué NO

| Dato / reporte | Sistema origen | ¿CISTEM lo puede exponer? |
|---|---|---|
| Flujo vehicular, indicadores operativos, aditivos | **CISTEMExporta** | Sí — es lo que pedimos |
| Consumo B2B, saldos, facturas, débitos, catálogo clientes | **CISTEM Flotillas** | Sí |
| Ganancia/cambio de precio combustible | **CISTEM GAS** | Sí |
| Nómina / lista de raya | Nomipaq, Contpaqi | No es CISTEM — integración por otra vía (SDK/BD de Nomipaq-Contpaqi) |
| Incidencias IMSS | SUA | No — trámite IMSS |
| Precios/facturas de compra de combustible | DAGAL | Proveedor externo — otra vía |
| Inventario/saldo de tanques | Veeder-Root (ATG) | Sistema de medición de tanques; puede que CISTEM ya lo consuma — **confirmar** |
| Asistencias (check in/out) | Reloj checador (vía Rogelio) | Confirmar si CISTEM lo integra o es aparte |

> **Este documento solo pide lo de la columna .** Lo demás se resuelve con otras integraciones (se listan para dar contexto completo del proceso).

---

## 3. Endpoints solicitados

Para cada uno: **origen** (reporte actual) · **uso hoy** · **dolor manual** · **endpoint propuesto** + ejemplo.

### CISTEMExporta

#### A. Flujo vehicular — sumario por hora
- **Origen:** `CISTEMExporta › Reporte Flujo Vehicular` (última hoja, sumario por hora).
- **Uso hoy:** Laura arma semanal el reporte **"Ventas de Hora Pico"** → lo vacía manual en *Flujo Semanal Histórico* y *Lts por Semana*.
- **Dolor:** extracción + captura manual cada lunes/martes.
```
GET /exporta/flujo-vehicular?estacion=R1&fecha_desde=2026-07-01&fecha_hasta=2026-07-07&agrupar=hora
```
```json
{
  "estacion": "R1",
  "rango": { "desde": "2026-07-01", "hasta": "2026-07-07" },
  "por_hora": [
    { "hora": "07:00", "vehiculos": 142, "litros": 3820.5, "venta": 88650.20 },
    { "hora": "08:00", "vehiculos": 168, "litros": 4510.0, "venta": 104580.00 }
  ]
}
```

#### B. Indicadores operativos — litros por periodo
- **Origen:** `CISTEMExporta › Indicadores Operativos`.
- **Uso hoy:** total de litros vendidos por semana.
```
GET /exporta/indicadores-operativos?estacion=R1&periodo=2026-W27
```
```json
{ "estacion": "R1", "periodo": "2026-W27",
  "litros": { "MAGNA": 210500.0, "PREMIUM": 48300.0, "DIESEL": 91200.0, "total": 350000.0 },
  "venta_total": 8120000.00 }
```

#### C. Aditivos — venta por despachador (comisiones)
- **Origen:** `CISTEMExporta › Reporte de Aditivos` (aceites, aguas, pinos). *(Ubicación exacta a confirmar — hoy "no se sabe dónde").*
- **Uso hoy:** Laura lo arma; Rodrigo paga **comisiones** a despachadores (fuera de nómina, semanal).
- **Dolor:** base de un pago semanal hecho a mano.
```
GET /exporta/aditivos?estacion=R1&periodo=2026-W27&desglose=despachador
```
```json
{
  "estacion": "R1", "periodo": "2026-W27",
  "por_despachador": [
    { "despachador_id": "D-014", "nombre": "…", "aceites": 22, "aguas": 40, "pinos": 15, "importe": 3120.00 }
  ]
}
```

### CISTEM Flotillas (B2B) — *coincide con el documento del CRM*

#### D. Comparativo mensual por cliente — consumo B2B
- **Origen:** `CISTEM Flotillas › Comparativo Mensual por Cliente`.
- **Uso hoy:** Laura arma **Clientes Empresariales** (diario) copiando/pegando desde este export.
```
GET /flotillas/comparativo-mensual?empresa=CIA-0087&mes=2026-06
```
```json
{ "empresa_id": "CIA-0087", "mes": "2026-06",
  "consumo": { "litros": 78450.0, "importe": 1815000.00 },
  "comparativo_mes_anterior": { "litros": 71200.0, "variacion_pct": 10.2 } }
```

#### E. Consulta de saldos — crédito B2B
- **Origen:** `CISTEM Flotillas › Consulta de Saldos`.
- **Uso hoy:** Laura arma la **Bonificación del 1%** y la base de vales (Alexia); Alexia el **reporte diario** de tesorería.
```
GET /flotillas/saldos?empresa=CIA-0087
```
```json
{ "empresa_id": "CIA-0087", "modalidad": "credito",
  "linea_credito": 200000.00, "saldo_disponible": 143210.50, "adeudo": 56789.50,
  "actualizado_en": "2026-07-08T20:00:00-07:00" }
```

#### F. Facturas por fecha
- **Origen:** `CISTEM Flotillas › Facturas por Fecha`.
- **Uso hoy:** Miguel arma la **Conciliación de Vales y Débitos** (mensual a Alberto).
```
GET /flotillas/facturas?fecha_desde=2026-06-01&fecha_hasta=2026-06-30&empresa=CIA-0087
```
```json
{ "data": [ { "folio": "F-2026-06-0123", "empresa_id": "CIA-0087", "fecha": "2026-06-03",
  "subtotal": 4520.00, "iva": 723.20, "total": 5243.20, "uuid_cfdi": "…" } ] }
```

#### G. Consumos de tarjeta por estación — débitos
- **Origen:** `CISTEM Flotillas › Consumos Tarjeta por Estación`.
- **Uso hoy:** Miguel arma la plantilla **Consumos por Débitos** (a Alberto).
```
GET /flotillas/consumos-tarjeta?estacion=R1&fecha=2026-07-08
```
```json
{ "estacion": "R1", "fecha": "2026-07-08",
  "data": [ { "tarjeta": "7501031311309", "empresa_id": "CIA-0087", "colaborador_id": "COL-1042",
    "producto": "DIESEL", "litros": 120.5, "importe": 3010.50, "hora": "09:41" } ] }
```

#### H. Catálogo de clientes / verificación de RFC
- **Origen:** `CISTEM Flotillas › Catálogo de clientes`.
- **Uso hoy:** Laura **verifica el RFC** contra el catálogo antes de facturar (soporte manual, y respaldo cuando el bot/web de facturación se cae).
```
GET /flotillas/clientes?rfc=TNO120315AB1
```
```json
{ "encontrado": true, "empresa_id": "CIA-0087", "razon_social": "Transportes del Norte SA de CV",
  "rfc": "TNO120315AB1", "regimen_fiscal": "601", "uso_cfdi": "G03", "cp_fiscal": "83000" }
```

### CISTEM GAS

#### I. Ganancia / cambio de precio de combustible
- **Origen:** `CISTEM GAS › Ganancia por Precio` (jala de los sistemas de estación R1/R2/R3).
- **Uso hoy:** Alberto lleva el **record de cambio de precio** (Magna/Premium/Diésel) — hoy vía DAGAL + Dropbox + captura manual.
```
GET /gas/ganancia-precio?estacion=R1&fecha=2026-07-08
```
```json
{ "estacion": "R1", "fecha": "2026-07-08",
  "precios": [ { "producto": "MAGNA", "costo": 21.10, "venta": 23.19, "margen": 2.09 },
               { "producto": "DIESEL", "costo": 22.40, "venta": 24.80, "margen": 2.40 } ] }
```

---

## 4. Convenciones (a confirmar con CISTEM)

- **Autenticación:** API key u OAuth2, con **sandbox** y **producción** separados.
- **Formato:** JSON (ideal) o CSV; UTF-8; fechas ISO-8601 con zona horaria.
- **Parámetros** de rango de fecha, estación y cliente en cada consulta.
- **Consulta incremental / paginación** en los de alto volumen (consumos, facturas).
- **Los mismos datos que hoy exportan a Excel** — nada nuevo, solo por API.

---

## 5. Preguntas para CISTEM

1. Estos reportes que hoy se exportan a Excel, ¿se generan desde un **backend con una capa de datos** que puedan exponer como **endpoint**?
2. ¿En qué **formato** podrían entregarlos (JSON, CSV, otro)?
3. ¿Cuáles de estos dependen de datos **externos** (DAGAL, Veeder-Root) y por lo tanto **no** son directamente suyos?
4. ¿El **reloj checador / asistencias** y el **inventario de tanques** los integra CISTEM, o son sistemas aparte?
5. ¿Manejan **autenticación** y **ambiente de pruebas (sandbox)**?
6. ¿Hay algún reporte que **NO** se pueda exponer por API (limitación técnica/licencia)?

---

## 6. Sinergia con el documento del CRM

Varios endpoints de **CISTEM Flotillas** aparecen en **ambos** documentos (CRM y administrativo): **Consulta de Saldos, Comparativo Mensual, Facturas por Fecha, Consumos Tarjeta por Estación**. → CISTEM los **construye una sola vez** y sirven a **dos consumidores** (el CRM y la operación administrativa). Conviene mencionárselo para que prioricen esos.

---

## 7. Cierre

En resumen: **CISTEM ya tiene estos datos y ya los consulta** para generar los Excel que hoy el equipo saca a mano. Pedimos exponerlos por **API** para **eliminar el trabajo manual de Excel-a-Excel**, dar respaldo digital y habilitar validaciones. Esperamos su **contrapropuesta** sobre qué pueden exponer y en qué forma.

Gracias — quedamos atentos.
