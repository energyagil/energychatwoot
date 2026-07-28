# Roadmap de funcionalidades — CRM Energy

Documento de estado y plan de trabajo del CRM (fork de Chatwoot) para Energy Gasolineras.
Mapea la solicitud original recibida por correo (8 puntos) contra lo ya construido, y define el trabajo pendiente con las decisiones de diseño acordadas.

Fecha de corte: 28 de julio de 2026.

---

## 1. Contexto

El CRM concentra la operación comercial de Energy sobre dos segmentos: B2B (Cuenta 1) y B2C (Cuenta 2). La fuente de verdad de la data financiera y de consumo es CISTEM; esa integración todavía no existe, por lo que las funcionalidades ya construidas operan hoy con datos de ejemplo (mock/seed) y se conectarán a CISTEM en una fase posterior.

La solicitud original del área comercial constaba de 8 puntos. De inicio se acotó el trabajo a 5 features; este documento aclara que el correo pedía más y ordena lo que falta.

---

## 2. Mapeo: solicitud original (correo) contra lo construido

| Punto del correo | Estado | Nota |
|---|---|---|
| 1. Visualización financiera (clientes, esquema, saldos, consumos, cargos/abonos, estado de cuenta, comparativo mensual, comportamiento) | Construido en UI | Corre sobre datos mock. La integración real con CISTEM que alimenta la data está pendiente. |
| 2. Semáforo de cartera y alertas de cobranza | Semáforo construido; alertas pendientes | El color se ve en la lista y el detalle. Falta el aviso activo de cobranza (ver pendiente de Notificaciones). |
| 3. Cliente Salud Comercial (score 0-100%) | Construido | Corre sobre datos mock. |
| 4. Administración y consulta de puntos (Energy Club) | Pendiente | No construido a nivel cliente individual. Solo existe lealtad a nivel flotilla. |
| 5. Registro de clientes desde la terminal bancaria | Pendiente (fuera del CRM) | Depende de la terminal bancaria; se mantiene en la lista. |
| 6. Alertas por consumos y beneficios fuera del patrón (antifraude) | Construido | Corre sobre datos mock. |
| 7. Módulo de Flotillas B2C | Construido | Corre sobre datos mock. |
| 8. Sistema Integral NPS | Pendiente | No construido. Diseño simplificado acordado (ver detalle abajo). |

Resumen: de los 8 puntos del correo, 5 están cubiertos (1, 2, 3, 6, 7). Faltan 3 completos (4, 5, 8) más el aviso activo de cobranza del punto 2 y la integración real con CISTEM que es transversal.

---

## 3. Estado de lo construido

Los cinco features siguientes están implementados y verificados de extremo a extremo, corriendo sobre datos de ejemplo:

1. Vista financiera del cliente B2B: clientes registrados, tipo de esquema, fecha de alta, saldos (inicial, disponible, pendiente), consumos realizados y pendientes, cargos y abonos, estado de cuenta, comparativo mensual y comportamiento de consumo.
2. Semáforo visual de cartera (verde, amarillo, naranja, rojo), visible en la lista de clientes y en el detalle.
3. Cliente Salud Comercial: score de 0 a 100% para anticipar abandono.
4. Alertas antifraude: detección de consumos o beneficios fuera del patrón habitual.
5. Módulo de Flotillas B2C: administración y seguimiento de flotillas, con lealtad a nivel flotilla y dashboard agregado.

Consideración transversal: todo lo anterior consume datos mock. El valor real llega cuando se conecte CISTEM.

---

## 4. Trabajo pendiente

### 4.1 Notificaciones en barra superior (campanita)

Unificar en el centro de notificaciones superior de Chatwoot dos tipos de eventos, en lugar de mecanismos separados:

- Avisos de cobranza derivados del semáforo (naranja: contacto inmediato; rojo: seguimiento prioritario).
- Alertas antifraude ya existentes.

Enfoque: reusar el componente de notificaciones que ya trae Chatwoot y alimentarlo con estos dos tipos de evento. Es la manera más rápida de hacer visibles alertas que hoy solo se ven entrando a cada vista.

Impacto y esfuerzo: alto impacto, esfuerzo chico-mediano. Reusa lo ya construido.

### 4.2 Energy Club — administración y consulta de puntos (correo punto 4)

Módulo nuevo a nivel cliente individual. Requisitos:

- Consultar los puntos acumulados de cada cliente.
- Validar que los puntos se hayan cargado correctamente después de cada consumo.
- Transferir puntos de una tarjeta anterior cuando un cliente se registre como nuevo, usando su número de teléfono.
- Visualizar el historial de acumulación y canje de puntos.
- Alta manual de clientes al Energy Club desde el CRM cuando falle el registro por QR.

Base de datos: formalizar un campo específico que marque en la BD quién es miembro del Energy Club y quién no. Los contactos del CRM pueden o no pertenecer al programa; ese campo los distingue. Existe una base cercana en los datos actuales (grupos de lealtad) que se puede formalizar como bandera de membresía.

### 4.3 Registro de clientes desde la terminal (correo punto 5)

Permitir que el vendedor registre clientes al programa de lealtad desde la terminal bancaria usando únicamente el número de teléfono, cuando el cliente no quiera escanear el QR en ese momento. Posteriormente el cliente descarga Energy Club para consultar y canjear.

Nota: es un frente fuera del CRM (depende de la terminal bancaria). Se mantiene en la lista por ser uno de los caminos de alta al Energy Club.

### 4.4 NPS — Sistema de gestión de la experiencia del cliente (correo punto 8)

Módulo de encuestas de satisfacción integrado al CRM, con diseño simplificado acordado.

Canal:

- Las encuestas salen del número de WhatsApp de Servicio al Cliente (no del de Energy Club). Ese número está vinculado al CRM, por lo que la respuesta se captura directamente y se almacena en la BD atada al contacto.

Datos a registrar por encuesta:

- Calificación NPS (0 a 10).
- Clasificación automática: Promotor (9-10), Pasivo (7-8), Detractor (0-6).
- Estación donde realizó la carga.
- Colaborador que brindó el servicio.
- Si el colaborador ofreció un producto o servicio adicional.
- Motivo de la calificación.
- Comentarios libres del cliente.

Simplificación acordada para no saturar al cliente:

- La encuesta se dispara porque el cliente cargó hoy, así que la estación y el colaborador se conocen del registro de la carga (transacción CISTEM) y se prellenan solos; no se preguntan.
- Al cliente solo se le pide: calificación (0-10), si le ofrecieron un producto (sí/no), motivo y comentario libre.
- Flujo híbrido progresivo:
  1. WhatsApp envía solo la pregunta del 0 al 10 (respuesta de un toque, máxima tasa de respuesta). Con eso ya se clasifica Promotor/Pasivo/Detractor.
  2. A quien respondió, se le envía un enlace a un formulario corto alojado en el CRM con las tres preguntas restantes (producto sí/no, motivo, comentario). Opcional.

Envío automático (regla simple): a todo cliente que haya cargado hoy y que pertenezca al Energy Club, se le envía la encuesta siempre que esa encuesta cumpla una de estas condiciones:

- Nunca ha sido enviada.
- Tiene más de 4 meses sin haber sido enviada.
- Fue enviada pero nunca respondida.

Además del envío automático, una opción permanente de "Encuesta de satisfacción" para que el cliente la conteste cuando quiera.

Valor estratégico (lo que hace útil al NPS): cruzar la calificación con la data existente en el CRM. Ejemplos:

- Cliente Promotor cuyo consumo disminuyó.
- Cliente Detractor con línea de crédito activa.
- Cliente Detractor de alto volumen de consumo.
- Cliente Promotor con potencial para Prepago, Crédito o Vales.
- Clientes frecuentes Promotores sin un esquema comercial adecuado.

Reconocimiento interno: usar los resultados para reconocer a la estación con mayor porcentaje de Promotores y al colaborador con más Promotores por mes o trimestre, e identificar estaciones con muchos Detractores para capacitación y mejora.

### 4.5 Integración real con CISTEM (transversal)

Construir el servicio de sincronización que reemplace los datos mock por datos reales de CISTEM. Alimenta los puntos 1, 2, 3 y 7, y es el que provee el disparo del NPS (quién cargó hoy, en qué estación, con qué colaborador).

Depende de:

- Que CISTEM cierre y exponga sus endpoints.
- Definir cuatro reglas de negocio pendientes con CISTEM: cálculo de adeudo, productos de aditivos, base de comisión de aditivos y costo para el cálculo de margen.
- Confirmar el dato de "despachador por transacción" para afinar la detección antifraude.

---

## 5. Priorización sugerida

1. Notificaciones (campanita): rápido, alto impacto, reusa lo construido.
2. Integración CISTEM: destraba el valor real de todo lo demás; depende de terceros, por lo que conviene empujarlo en paralelo.
3. Energy Club (puntos): cercano a lo ya construido; requiere formalizar la bandera de membresía.
4. NPS: mayor alcance; conviene tratarlo como fase propia.
5. Registro desde terminal: fuera del CRM; se coordina con el frente de terminal bancaria.

---

## 6. Dependencias y notas

- Los features 1, 2, 3 y 7 corren con datos mock hasta que exista la integración CISTEM.
- El NPS depende del feed de transacciones de CISTEM para prellenar estación y colaborador y para disparar el envío automático.
- El Energy Club y el registro desde terminal comparten la necesidad de una bandera de membresía al programa de lealtad en la BD.
