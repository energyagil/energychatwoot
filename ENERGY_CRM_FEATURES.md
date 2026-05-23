# Energy B2B CRM — Documentación de Funcionalidades

**Versión base:** Chatwoot v4.13.0 (Enterprise)
**Nombre comercial:** Energy B2B
**Industria:** Distribución de combustible B2B (gasolineras, flotillas, minería, aviación)
**Mercado:** México — Baja California
**Idioma:** Español (es)
**URL:** https://crm.logoratorio.com
**Última actualización:** 21 de mayo de 2026

---

## Tabla de contenidos

1. [Identidad y Marca](#1-identidad-y-marca)
2. [Navegación Principal](#2-navegación-principal)
3. [Conversaciones](#3-conversaciones)
4. [Contactos](#4-contactos)
5. [Empresas](#5-empresas)
6. [Pipelines (CRM de Ventas)](#6-pipelines-crm-de-ventas)
7. [Informes y Analítica](#7-informes-y-analítica)
8. [Campañas](#8-campañas)
9. [Ajustes y Administración](#9-ajustes-y-administración)
10. [Datos de Demostración](#10-datos-de-demostración)

---

## 1. Identidad y Marca

### Logo y assets visuales
- Logo principal en SVG (modo claro y oscuro) ubicado en `/brand-assets/`
- Logo PNG adicional (`energy-logo.png`) para la pantalla de login
- Favicon/thumbnail circular azul (#2781F6) con diseño de checkmark blanco y texto "Energy"
- Colores de marca: azul primario (#2781F6), fondo claro

### Idioma
- Interfaz completamente en español (locale `es`)
- Pantalla de login: "Iniciar sesión en Energy"
- Placeholder de email: "ejemplo@nombredeempresa.com"
- Moneda: MXN (pesos mexicanos) con formato `es-MX`

---

## 2. Navegación Principal

La barra lateral izquierda contiene las siguientes secciones:

### 2.1 Mi bandeja de entrada
- Muestra las conversaciones asignadas al usuario actual
- Badge con conteo de mensajes no leídos

### 2.2 Conversaciones
Menú expandible con sub-secciones:
- **Todas las conversaciones** — Vista general de todas las conversaciones del equipo
- **Menciones** — Conversaciones donde se mencionó al usuario
- **Participar** — Conversaciones que el usuario está observando
- **Desatendido** — Conversaciones sin respuesta reciente

Sub-grupos dinámicos:
- **Carpetas** — Vistas personalizadas guardadas con filtros
- **Equipos** — Conversaciones agrupadas por equipo
- **Canales** — Conversaciones agrupadas por inbox/canal (se oculta automáticamente el inbox "Acme Support")
- **Etiquetas** — Conversaciones filtradas por etiqueta de color

### 2.3 Contactos
- **Todos los contactos** — Directorio completo
- **Activos** — Contactos con actividad reciente
- **Segmentos** — Filtros personalizados guardados
- **Etiquetados** — Contactos filtrados por etiqueta

### 2.4 Empresas
- **Todas las empresas** — Directorio de empresas/organizaciones

### 2.5 Pipelines
- Acceso al módulo CRM de ventas (tablero Kanban)

### 2.6 Informes
- **Resumen** — Dashboard en tiempo real
- **Dashboard Enterprise** — Analítica avanzada de pipelines
- **Conversaciones** — Métricas de tiempos de respuesta
- **Canales** — Reporte cruzado de canales, pipeline y agentes

### 2.7 Campañas
- **Live chat** — Campañas de chat en vivo
- **SMS** — Campañas por mensaje de texto
- **WhatsApp** — Campañas por WhatsApp

### 2.8 Ajustes
19 módulos de configuración (ver sección 9)

### Elementos adicionales
- **Buscador global** con atajo Cmd+K / Ctrl+K
- **Botón de nueva conversación** para iniciar mensajes
- **Menú de perfil** en la parte inferior con acceso a atajos de teclado

---

## 3. Conversaciones

### 3.1 Canales de comunicación soportados

| Canal | Tipo | Descripción |
|-------|------|-------------|
| Email | `Channel::Email` | Correo electrónico (soporta Microsoft y Google) |
| WhatsApp | `Channel::Whatsapp` | WhatsApp Cloud API |
| Web Widget | `Channel::WebWidget` | Chat en vivo embebido en sitio web |
| SMS/Twilio | `Channel::TwilioSms` | Mensajes SMS |
| Facebook | `Channel::FacebookPage` | Facebook Messenger |
| Instagram | `Channel::Instagram` | Mensajes directos de Instagram |
| Telegram | `Channel::Telegram` | Bot de Telegram |
| Twitter/X | `Channel::TwitterProfile` | Mensajes directos |
| Line | `Channel::Line` | Plataforma Line |
| TikTok | `Channel::Tiktok` | Mensajería TikTok |
| Voz | `Channel::Voice` | Llamadas telefónicas |
| API | `Channel::Api` | Integraciones personalizadas |

**Inboxes configurados actualmente:**
- **Energy Ventas (Email)** — ventas@energyb2b.mx
- **Energy WhatsApp** — +526641234567

### 3.2 Estados de conversación

| Estado | Descripción |
|--------|-------------|
| Abierta | Conversación activa en espera de acción |
| Resuelta | Conversación completada |
| Pendiente | En espera de acción del agente |
| Pospuesta | Oculta temporalmente (snooze) |

**Opciones de posponer (snooze):**
- Hasta la próxima respuesta del contacto
- 1 hora desde ahora
- Hasta mañana
- Hasta la próxima semana
- Hasta el próximo mes
- Fecha/hora personalizada

### 3.3 Prioridad de conversación

| Prioridad | Descripción |
|-----------|-------------|
| Ninguna | Sin prioridad asignada (default) |
| Urgente | Máxima prioridad |
| Alta | Por encima de lo normal |
| Media | Prioridad estándar |
| Baja | Por debajo de lo normal |

### 3.4 Vista de conversación

**Modos de visualización:**
- **Condensado** — Lista de conversaciones visible junto al chat
- **Expandido** — Vista de conversación a ancho completo

**Panel lateral de contacto:**
- Se abre por defecto al entrar a una conversación
- Se puede colapsar/expandir manualmente
- Estado persistente entre sesiones

### 3.5 Acciones sobre una conversación

- **Asignar agente** — Dropdown con lista de agentes + opción "Autoasignarme"
- **Asignar equipo** — Asignar a un equipo específico
- **Cambiar prioridad** — Seleccionar nivel de urgencia
- **Agregar etiquetas** — Etiquetar para organización
- **Agregar participantes** — Observadores que reciben notificaciones
- **Posponer** — Snooze con opciones de tiempo
- **Resolver/Reabrir** — Cambiar estado de la conversación

### 3.6 Filtros avanzados de conversación

Campos disponibles para filtrar:
- Estado (abierta, resuelta, pendiente, pospuesta)
- Agente asignado
- Prioridad
- Nombre del inbox/canal
- Equipo asignado
- Identificador de conversación
- Nombre de campaña
- Etiquetas
- Fecha de creación (rango)
- Última actividad (rango)
- Idioma del navegador
- URL de referencia

Se pueden combinar múltiples condiciones y guardar como "Vista personalizada" (carpeta).

### 3.7 Búsqueda global

- Busca en todas las conversaciones, contactos y mensajes
- Accesible desde la barra lateral o con Cmd+K / Ctrl+K
- Búsqueda por nombre, email, teléfono, contenido de mensaje

---

## 4. Contactos

### 4.1 Campos estándar del contacto

| Campo | Tipo | Descripción |
|-------|------|-------------|
| Nombre | Texto editable | Nombre completo del contacto |
| Email | Texto con enlace | Correo electrónico (clic para enviar, copiar) |
| Teléfono | Texto con enlace | Número telefónico (clic para llamar, copiar) |
| Identificador | Solo lectura | ID único del contacto |
| Empresa | Texto editable | Nombre de la empresa asociada |
| Ubicación | Texto | Ciudad, país (con bandera emoji) |
| Descripción | Texto largo | Notas/bio del contacto |

### 4.2 Campos específicos de Energy B2B

Estos campos personalizados están diseñados para el negocio de combustibles:

| Campo | Emoji | Descripción | Ejemplo |
|-------|-------|-------------|---------|
| Vehículo | 🚛 | Modelo + año del vehículo | "Kenworth T680 (2023)" |
| Placa | 🔖 | Número de placa vehicular | "BCN-1234-A" |
| Litros acumulados | ⛽ | Total de litros comprados | "85,000 L" |
| Estación favorita | 📍 | Estación de carga preferida | "Energy Otay #3" |

Los datos se almacenan en `additional_attributes` y soportan formato camelCase y snake_case.

### 4.3 Panel lateral del contacto (en conversación)

El panel derecho dentro de una conversación muestra secciones colapsables y reordenables mediante drag-and-drop:

1. **Información del contacto** — Avatar, nombre, email, teléfono, empresa, ubicación, campos Energy
2. **Acciones de conversación** (abierto por default) — Asignar agente, equipo, prioridad, etiquetas
3. **Participantes** — Agentes observando (hasta 4 avatares + "+X más")
4. **Información de conversación** — Timestamp, idioma del navegador, URL referente, info de navegador/OS, IP
5. **Atributos personalizados** — Campos dinámicos definidos por el administrador
6. **Conversaciones anteriores** — Historial de interacciones con el mismo contacto
7. **Macros** — Plantillas de respuesta rápida (requiere feature flag)
8. **Notas del contacto** — Notas internas con editor de texto rico, autor y timestamp
9. **Historial de recargas** — Registro detallado de compras de combustible (ver 4.5)
10. **Productos canjeados** — Historial de recompensas del programa de lealtad

### 4.4 Gestión de contactos (página dedicada)

**Vistas de lista:**
- Todos los contactos
- Contactos activos (con actividad reciente)
- Por etiqueta
- Segmentos personalizados (filtros guardados)

**Ordenamiento:**
- Por última actividad (asc/desc)
- Por fecha de creación (asc/desc)

**Acciones masivas (bulk):**
- Seleccionar múltiples contactos con checkbox
- Asignar etiquetas en lote
- Eliminar contactos en lote

**Vista detallada del contacto** (pestañas):
- **Atributos** — Campos personalizados
- **Historial** — Timeline de conversaciones
- **Notas** — Notas internas
- **Recargas** — Historial de compras de combustible
- **Canjes** — Productos redimidos (programa de lealtad)

### 4.5 Historial de recargas de combustible

Componente especializado para el negocio de Energy:

**Resumen:**
- Total de litros acumulados
- Monto total gastado (MXN)

**Detalle por recarga (ordenado por fecha descendente):**
- Nombre de la estación
- Fecha (formato "MMM DD, YYYY")
- Tipo de combustible (Premium / Diésel / Regular) — con badge de color
- Litros cargados
- Precio por litro
- Método de pago
- Costo total (formato moneda MXN)

### 4.6 Acciones sobre un contacto

- **Nuevo mensaje** — Iniciar conversación (seleccionar inbox)
- **Llamar** — Iniciar llamada de voz
- **Editar** — Modificar datos en modal
- **Fusionar** — Combinar contactos duplicados
- **Bloquear/Desbloquear** — Impedir nuevas conversaciones
- **Eliminar** — Eliminación permanente (solo administradores)

### 4.7 Perfiles de redes sociales

- Twitter (screen_name)
- Telegram (username)
- Perfiles sociales personalizados

---

## 5. Empresas

### 5.1 Funcionalidad

- Directorio de empresas/organizaciones
- Cada empresa puede tener múltiples contactos asociados
- Vista de lista con búsqueda y filtrado
- Las oportunidades del pipeline pueden vincularse a una empresa

---

## 6. Pipelines (CRM de Ventas)

### 6.1 Estructura del Pipeline

Cada pipeline tiene:
- **Nombre** (único por cuenta)
- **Descripción** (texto opcional)
- **Etapas** (stages) — lista ordenada por posición

**Etapas predeterminadas al crear un pipeline nuevo:**
1. Prospecto
2. Contactado
3. Cotización
4. Negociación
5. Cerrado

Las etapas se pueden agregar, renombrar, reordenar y eliminar. Una etapa no se puede eliminar si tiene oportunidades asignadas.

### 6.2 Vista del Pipeline (Tablero Kanban)

El módulo principal de Pipelines es un **tablero Kanban** con scroll horizontal:

- Cada columna representa una **etapa** del pipeline
- Las columnas muestran: nombre de la etapa, cantidad de oportunidades, valor total en MXN
- Las **tarjetas** (oportunidades) se arrastran entre columnas y dentro de la misma columna (drag-and-drop con vuedraggable)
- Botón "+ Oportunidad" al pie de cada columna para agregar rápidamente
- Header con: botón de regreso, nombre del pipeline, botones Dashboard / Editar / Eliminar

### 6.3 Oportunidad (tarjeta Kanban)

Cada tarjeta muestra:

| Elemento | Descripción |
|----------|-------------|
| Nombre | Título de la oportunidad |
| Estatus | Punto de color + texto (ej. 🔵 En proceso) |
| Prioridad | Ícono solo si es "Alta" (chevrons-up rojo) |
| Siguiente acción | Texto de la próxima tarea + fecha límite |
| Indicador vencido | Texto en rojo si la fecha límite ya pasó |
| Valor | Monto en MXN (verde) |
| Contacto | Avatar + nombre del contacto vinculado |
| Empresa | Nombre de la empresa |
| Actividades | Íconos pequeños con conteos (📞2 📍1 ✉3 👥0) |
| Agente asignado | Avatar del responsable |
| Notas | Badge con conteo de notas |

### 6.4 Campos de la Oportunidad

**Campos principales:**

| Campo | Tipo | Requerido | Descripción |
|-------|------|-----------|-------------|
| Nombre | Texto | Sí | Título descriptivo de la oportunidad |
| Valor | Número (MXN) | No | Monto monetario del negocio |
| Etapa | Select | Sí | Etapa actual del pipeline |
| Estatus | Select | No | Estado del prospecto (default: En proceso) |
| Prioridad | Select | No | Nivel de prioridad (default: Media) |
| Siguiente acción | Texto | No | Descripción de la próxima tarea |
| Fecha límite | Fecha | No | Deadline de la siguiente acción |
| Contacto | Select | No | Contacto vinculado |
| Empresa | Select | No | Empresa vinculada |
| Agente asignado | Select | No | Responsable de la oportunidad |

### 6.5 Estatus de oportunidad

| Estatus | Emoji | Color | Descripción |
|---------|-------|-------|-------------|
| Cliente | 🟢 | Teal | Negocio ganado, es cliente activo |
| En proceso | 🔵 | Azul | Negociación activa en curso |
| Interés leve | 🟠 | Ámbar | Mostró interés pero no avanza |
| Sin respuesta | 🟡 | Iris | No ha respondido a follow-ups |
| No interesado | 🔴 | Rojo | Rechazó la propuesta |
| Pausado | ⚫ | Gris | Negociación en pausa temporal |

### 6.6 Prioridad de oportunidad

| Prioridad | Ícono | Color |
|-----------|-------|-------|
| Alta | ⏫ (chevrons-up) | Rojo |
| Media | ➖ (minus) | Ámbar |
| Baja | ⏬ (chevron-down) | Gris |

### 6.7 Datos del negocio (custom_attributes)

Campos adicionales específicos para el negocio de combustibles, almacenados como JSON:

| Campo | Placeholder/Ejemplo | Descripción |
|-------|---------------------|-------------|
| Tipo de negocio | "Gasolinera, Flotilla" | Giro del prospecto |
| Litros mensuales | 85000 | Consumo estimado mensual |
| Unidades | 45 | Cantidad de vehículos/unidades |
| Empresa actual | "Competidor SA" | Proveedor actual de combustible |
| Estaciones de interés | "Otay, Rosarito" | Estaciones donde quiere cargar |
| Ubicación | "Monterrey, NL" | Ubicación geográfica del negocio |

### 6.8 Notas de oportunidad

- Texto libre asociado a cada oportunidad
- Muestra autor (avatar + nombre) y timestamp
- Atajo de teclado: Ctrl+Enter / Cmd+Enter para guardar
- Ordenadas por fecha (más recientes primero)
- Se pueden eliminar individualmente

### 6.9 Actividades de oportunidad

Sistema de tracking de interacciones con 4 tipos:

| Tipo | Ícono | Color | Descripción |
|------|-------|-------|-------------|
| Llamada | 📞 (phone) | Azul | Llamada telefónica realizada |
| Visita | 📍 (map-pin) | Teal | Visita presencial al prospecto |
| Info enviada | ✉️ (send) | Ámbar | Material/cotización enviada |
| Reunión | 👥 (users) | Iris | Reunión o junta realizada |

**Funcionalidad:**
- **Botones de acción rápida** — Un clic para registrar una actividad del tipo seleccionado
- **Timeline** — Lista cronológica de todas las actividades con ícono, tipo, fecha, autor y nota opcional
- **Conteos en tarjeta Kanban** — Cada tarjeta muestra íconos pequeños con el total de actividades por tipo
- Se pueden eliminar actividades individualmente

### 6.10 Panel de detalle de oportunidad

Vista modal a ancho completo que muestra:
- Grid de 2 columnas con todos los campos de la oportunidad
- Indicador visual de vencimiento (rojo si la fecha límite pasó)
- Sección "Datos del negocio" con campos custom (solo si hay datos)
- Componente de actividades con botones rápidos y timeline
- Componente de notas con entrada de texto y listado
- Botones: Editar (abre formulario) y Eliminar (con confirmación de 2 clics)

### 6.11 Lista de Pipelines

Vista principal `/pipelines` que muestra todos los pipelines como tarjetas:
- Nombre y descripción del pipeline
- Cantidad de etapas
- Total de oportunidades
- Valor total en MXN
- Botón "Nuevo pipeline" para crear uno desde cero
- Clic en la tarjeta → abre el tablero Kanban

### 6.12 Eliminar pipeline

- Confirmación destructiva con advertencia: "Se eliminarán todas las oportunidades y notas asociadas"
- Cascada: elimina oportunidades → notas → actividades

---

## 7. Informes y Analítica

### 7.1 Resumen (Live Reports / Overview)

**Ruta:** `/reports/overview`

Vista en tiempo real con métricas operativas:
- Conversaciones abiertas, desatendidas, no asignadas, pendientes
- Estado de disponibilidad de agentes
- KPIs de pipeline: total oportunidades, valor total, tasa de cierre, acciones vencidas
- Distribución por estatus de oportunidades
- Embudo (funnel) visual por etapa del pipeline
- Desglose de actividades
- Resumen por pipeline individual (clickeable para navegar al tablero)

### 7.2 Dashboard Enterprise (Pipeline Analytics)

**Ruta:** `/pipelines/dashboard`

Dashboard analítico agregado de todos los pipelines:

**Filtro de período** con 8 opciones:
- Todo el tiempo
- Últimos 7 días
- Últimos 30 días
- Este mes
- Mes pasado
- Este trimestre
- Este año
- Personalizado (rango de fechas)

**6 tarjetas KPI:**

| Métrica | Descripción |
|---------|-------------|
| Total oportunidades | Conteo total de oportunidades en todos los pipelines |
| Valor total | Suma en MXN de todas las oportunidades |
| Tasa de cierre | % de oportunidades con estatus "Cliente" |
| Ticket promedio | Valor promedio por oportunidad |
| Acciones vencidas | Oportunidades con fecha límite pasada (rojo si > 0) |
| Total actividades | Suma de todas las actividades registradas |

**Secciones adicionales:**
- **Distribución por estatus** — Conteo + valor por cada uno de los 6 estatus, con colores
- **Embudo por etapa** — Barras horizontales proporcionales mostrando cantidad y valor MXN por etapa
- **Distribución por prioridad** — Conteo por nivel de prioridad (alta/media/baja)
- **Desglose de actividades** — Grid 2×2 con totales por tipo de actividad
- **Resumen por pipeline** — Lista clickeable con oportunidades y valor por pipeline

### 7.3 Reporte de Conversaciones

**Ruta:** `/reports/conversation`

**Métricas:**
- Conteo de conversaciones
- Mensajes entrantes
- Mensajes salientes
- Tiempo promedio de primera respuesta
- Tiempo promedio de resolución
- Total de resoluciones
- Tiempo de respuesta

**Filtros:**
- Rango de fechas (desde/hasta)
- Agrupación temporal (diario, semanal, mensual)
- Toggle de horas laborales (on/off)

**Visualización:**
- Gráficas de series de tiempo para cada métrica
- Opción de descarga de datos

### 7.4 Reporte por Canales

**Ruta:** `/reports/channels`

Reporte integral que cruza conversaciones, canales, pipeline y agentes:

**Filtro de período:** Mismo esquema que Dashboard Enterprise (8 opciones + personalizado)

**Sección 1 — Tarjetas KPI:**
- Total conversaciones
- Mensajes entrantes
- Mensajes salientes
- Total mensajes
- Conversaciones resueltas

**Sección 2 — Desglose por canal:**
Tabla con columnas: Canal | Conversaciones | Entrantes | Salientes | Resueltas
- Incluye barras proporcionales de distribución porcentual
- Canales identificados con emoji: ✉️ Email, 📱 WhatsApp, 🌐 Web, 🔌 API, 💬 SMS, ✈️ Telegram, 📘 Facebook

**Sección 3 — Canal × Etapa del Pipeline (Matriz):**
- Tabla cruzada mostrando cuántos contactos de cada canal están en cada etapa del pipeline
- Ej: WhatsApp → Prospecto: 5, Contactado: 3, Cotización: 2
- Mensaje informativo si no hay datos cruzados

**Sección 4 — Rendimiento por Agente × Canal:**
Tabla: Agente | Canal | Conversaciones | Mensajes | Resueltas
- Ordenada por volumen de conversaciones (descendente)

**Sección 5 — Conversaciones por canal en el tiempo:**
- Gráfica de barras apiladas por semana
- Una barra por canal por período

### 7.5 Reportes por Agente

**Rutas:** `/reports/agent` (clásico) o `/reports/agents_overview` (revisado)
- Vista general de todos los agentes
- Vista individual por agente con métricas detalladas
- Requiere permisos de administrador o `report_manage`

### 7.6 Reportes por Inbox

**Rutas:** `/reports/inboxes` (clásico) o `/reports/inboxes_overview` (revisado)
- Vista general de todos los inboxes
- Vista individual por inbox
- Mismas métricas de conversación que el reporte por agente

### 7.7 Reportes por Equipo

**Rutas:** `/reports/teams` (clásico) o `/reports/teams_overview` (revisado)
- Vista general de todos los equipos
- Vista individual por equipo

### 7.8 Reportes por Etiqueta

**Rutas:** `/reports/label` (clásico) o `/reports/labels_overview` (revisado)
- Vista general de todas las etiquetas
- Vista individual por etiqueta

### 7.9 Reporte de Bot

**Ruta:** `/reports/bot`

- Resoluciones del bot
- Handoffs (transferencias a agente humano)
- Gráficas de tendencia por período
- Filtros: rango de fechas, agrupación temporal

### 7.10 Reporte CSAT (Satisfacción del Cliente)

**Ruta:** `/reports/csat`

- Métricas de satisfacción (calificación 1-5 estrellas)
- Tabla paginada de respuestas individuales
- **Filtros:** Rango de fechas, agentes, inbox, equipo, calificación
- Descarga de datos disponible

### 7.11 Reporte SLA (Acuerdos de Nivel de Servicio)

**Ruta:** `/reports/sla`

- Tasa de cumplimiento de SLA (%)
- Número de incumplimientos (breaches)
- Conversaciones monitoreadas
- **Filtros:** Rango de fechas, agente, inbox, equipo, política SLA, etiquetas
- Descarga de datos disponible

---

## 8. Campañas

### 8.1 Tipos de campaña

| Tipo | Descripción |
|------|-------------|
| Live chat | Mensajes proactivos en el widget de chat web |
| SMS | Campañas masivas por mensaje de texto |
| WhatsApp | Campañas masivas por WhatsApp |

### 8.2 Funcionalidad

- Crear, editar y eliminar campañas
- Segmentar audiencia
- Programar envíos
- Monitorear métricas de entrega

---

## 9. Ajustes y Administración

### 9.1 Módulos de configuración

| Módulo | Descripción |
|--------|-------------|
| Cuenta | Configuración general de la cuenta |
| Agentes | Gestión de usuarios del equipo |
| Equipos | Crear y administrar equipos de trabajo |
| Asignación de agentes | Políticas de asignación automática (requiere feature flag) |
| Bandejas de entrada (Inboxes) | Configurar canales de comunicación |
| Etiquetas | Crear etiquetas de color para organizar |
| Atributos personalizados | Definir campos adicionales para contactos y conversaciones |
| Automatización | Reglas automáticas (triggers y acciones) |
| Agent Bots | Configurar bots de respuesta automática |
| Macros | Secuencias de acciones rápidas predefinidas |
| Respuestas predefinidas | Plantillas de respuesta (canned responses) |
| Integraciones | Conectar con herramientas externas |
| Registros de auditoría | Historial de acciones administrativas |
| Roles personalizados | Definir permisos granulares por rol |
| SLA | Configurar políticas de nivel de servicio |
| Flujo de conversación | Reglas de workflow para conversaciones |
| Seguridad | Configuración de autenticación y seguridad |
| Facturación | Gestión del plan y pagos |

### 9.2 Roles y permisos

| Rol | Descripción |
|-----|-------------|
| Administrador | Acceso completo a toda la plataforma |
| Agente | Acceso a conversaciones, contactos y funcionalidades asignadas |
| `report_manage` | Permiso específico para acceder a informes |

---

## 10. Datos de Demostración

### 10.1 Inboxes de demostración

| Inbox | Canal | Dirección |
|-------|-------|-----------|
| Energy Ventas (Email) | Email | ventas@energyb2b.mx |
| Energy WhatsApp | WhatsApp | +526641234567 |

### 10.2 Agentes del equipo

| Nombre | Email | Rol |
|--------|-------|-----|
| John | john@acme.inc | Administrador |
| Ana García | ana.garcia@energy.mx | Agente |
| Carlos Mendoza | carlos.mendoza@energy.mx | Agente |
| María López | maria.lopez@energy.mx | Agente |
| Roberto Sánchez | roberto.sanchez@energy.mx | Agente |

### 10.3 Contactos de demostración

| Contacto | Empresa | Giro |
|----------|---------|------|
| Ing. Ricardo Vega | Transportes León | Operación de flotillas |
| Lic. Patricia Soto | Grupo Triunfo SA | Gasolinera |
| Fernando Ruiz | Express Fuel SA | Operador de estación |
| Ing. Laura Castillo | AeroBC SA | Combustible de aviación |
| Marco Torres | Baja Build SA | Construcción |
| Dra. Gabriela Peña | CETYS Universidad | Universidad |
| Juan Carlos Ibarra | Grupo Minero BC | Operaciones mineras |
| Alejandra Morales | Cervecería Insurgente | Cervecería |

### 10.4 Conversaciones de demostración

**4 conversaciones por Email:**
1. Cotización de diésel para flotilla de transporte (45 unidades, 85K L/mes)
2. Propuesta de partnership para estación de servicio
3. Consulta de combustible de aviación (Jet A-1) con certificación IATA
4. Suministro de diésel para generadores universitarios (30K L/mes)

**4 conversaciones por WhatsApp:**
1. Express Fuel — Instalación de sensores IoT de monitoreo
2. Baja Build — Entrega urgente de diésel (15K L)
3. Grupo Minero BC — Consulta de volumen grande (400K L/mes)
4. Cervecería Insurgente — Renovación de contrato con capacidad ampliada

---

## Resumen de capacidades principales

| Categoría | Funcionalidades |
|-----------|----------------|
| **Comunicación** | 12 canales (Email, WhatsApp, Web, SMS, Facebook, Instagram, Telegram, Twitter, Line, TikTok, Voz, API) |
| **CRM de Ventas** | Pipelines Kanban, oportunidades con drag-and-drop, 6 estatus, 3 prioridades, notas, actividades, campos personalizados de negocio |
| **Contactos** | Directorio con campos Energy B2B (vehículo, placa, litros, estación), historial de recargas, programa de lealtad |
| **Analítica** | 11 tipos de reportes (Live, Dashboard Enterprise, Conversaciones, Canales, Agentes, Inboxes, Equipos, Etiquetas, Bot, CSAT, SLA) |
| **Automatización** | Reglas de automatización, macros, bots, asignación automática |
| **Campañas** | Live chat, SMS, WhatsApp masivo |
| **Administración** | 18 módulos de configuración, roles y permisos, auditoría |
