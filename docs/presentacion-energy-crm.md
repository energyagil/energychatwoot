# Energy CRM — Plataforma de Inteligencia Comercial y Operativa

## Slide 1: Portada

**Energy CRM**
Plataforma de Inteligencia Comercial y Operativa para el Sector Energetico

Dos soluciones en una plataforma:
- **Energy B2B** — Ventas corporativas y gestion de pipeline
- **Energy B2C** — Operacion de gasolineras, lealtad y retencion de clientes

---

## Slide 2: Vision General

Energy CRM es una plataforma integral construida sobre tecnologia enterprise que unifica la gestion comercial B2B y la operacion B2C en un solo ecosistema.

**Arquitectura:**
- Backend: Ruby on Rails 7.1 + PostgreSQL
- Frontend: Vue 3 + Vite
- Infraestructura: Railway (Cloud)
- Canales: WhatsApp, Live Chat, Email, API

**Cada cuenta tiene su propio universo de funcionalidades**, adaptado a su modelo de negocio.

---

## Slide 3: Modulos Compartidos

Ambas cuentas (B2B y B2C) comparten estos modulos base:

| Modulo | Descripcion |
|--------|-------------|
| **Conversaciones** | Bandeja unificada multicanal (WhatsApp, Live Chat, Email). Vistas por mencion, participacion, sin atender, carpetas personalizadas, equipos, canales y etiquetas |
| **Contactos** | Gestion completa con atributos personalizados, segmentos, etiquetas. Historial de recargas y canjes integrado |
| **Campanas** | Live Chat y WhatsApp. Envio masivo y automatizado |
| **Pipelines** | Tablero Kanban drag-and-drop con etapas personalizables |
| **Ajustes** | 18 modulos de configuracion (ver slide dedicado) |

---

## Slide 4: Configuracion y Administracion (Ajustes)

18 modulos de configuracion disponibles:

| Modulo | Que hace |
|--------|----------|
| Configuracion de cuenta | Nombre, idioma, zona horaria, branding |
| Agentes | Alta/baja de usuarios, roles, permisos |
| Equipos | Agrupacion de agentes por funcion |
| Bandejas de entrada | Canales WhatsApp, Web Chat, Email, API |
| Etiquetas | Organizacion y clasificacion de conversaciones |
| Atributos personalizados | Campos custom para contactos y conversaciones |
| Automatizacion | Reglas automaticas (asignacion, etiquetado, notificaciones) |
| Agent Bots | Chatbots configurables por canal |
| Macros | Acciones rapidas predefinidas (1 click) |
| Respuestas predeterminadas | Plantillas de respuesta rapida |
| Integraciones | Conexion con apps externas |
| Registros de auditoria | Log de todas las acciones del sistema |
| Roles personalizados | Permisos granulares por rol |
| SLA | Acuerdos de nivel de servicio y tiempos de respuesta |
| Flujos de trabajo | Workflows de conversacion automatizados |
| Seguridad | Autenticacion, sesiones, politicas de acceso |
| Facturacion | Plan, uso, pagos |
| Asignacion de agentes | Politicas avanzadas de distribucion (feature flag) |

---

## Slide 5: Energy B2B — Ventas Corporativas

**Enfoque:** Gestion del pipeline de ventas B2B para clientes corporativos del sector energetico (flotillas, gasolineras, distribuidores).

**Modulos exclusivos B2B:**
- Empresas (Companies)
- Reportes e Informes
- Dashboard Enterprise

---

## Slide 6: B2B — Empresas

Modulo completo de gestion de cuentas corporativas:

- **Directorio de empresas** con busqueda y filtrado
- **Ficha de empresa** con estadisticas:
  - Total de litros consumidos
  - Total de vehiculos/unidades
  - Estacion preferida
  - Numero de colaboradores
- **Contactos vinculados** — tabla de personas asociadas a cada empresa
- **CRUD completo** — crear, editar, eliminar empresas y sus contactos

---

## Slide 7: B2B — Pipeline de Ventas (Kanban)

Tablero Kanban con gestion avanzada de oportunidades:

**Tarjeta de oportunidad muestra:**
- Nombre y valor en MXN
- Estatus (6 niveles): Cliente, En proceso, Interes leve, Sin respuesta, No interesado, Pausado
- Prioridad: Alta, Media, Baja (con iconos de color)
- Indicador de accion vencida (rojo si paso la fecha)
- Contadores de actividades (llamadas, visitas, info enviada, reuniones)

**Formulario de oportunidad incluye:**
- Datos basicos: nombre, valor, etapa, contacto, empresa, asignado
- Estatus y prioridad
- Siguiente accion + fecha limite
- Campos Energy: tipo de negocio, ubicacion, litros mensuales, unidades, empresa actual, estaciones de interes

**Panel de detalle:**
- Vista completa con edicion inline
- Actividades (4 tipos con creacion rapida)
- Notas libres por oportunidad

---

## Slide 8: B2B — Dashboard Enterprise

Panel de inteligencia del pipeline con filtro por periodo:

**KPIs principales:**
- Total de oportunidades
- Valor total del pipeline (MXN)
- Tasa de conversion (win rate)
- Valor promedio por deal
- Acciones vencidas
- Total de actividades

**Visualizaciones:**
- Distribucion por estatus (grid de cards coloreados)
- Funnel por etapa (barras horizontales proporcionales)
- Desglose por prioridad
- Desglose por tipo de actividad
- Resumen por pipeline (cards clickeables)

---

## Slide 9: B2B — Reportes

4 tipos de reportes disponibles:

| Reporte | Contenido |
|---------|-----------|
| **Overview** | Dashboard en tiempo real con metricas generales |
| **Dashboard Enterprise** | Analisis completo del pipeline (ver slide anterior) |
| **Conversaciones** | Volumen, tiempos de respuesta, resolucion |
| **Canales** | Rendimiento por canal (WhatsApp, Web, etc.) |

Reportes adicionales accesibles: por agente, por inbox, por equipo, por etiqueta, SLA, CSAT, bots.

---

## Slide 10: Energy B2C — Operacion de Gasolineras

**Enfoque:** Inteligencia comercial y operativa para la red de gasolineras Energy. Soporte a clientes finales, programa de lealtad y retencion.

**Modulo exclusivo B2C:**
- Inteligencia Comercial (Dashboard B2C)

**Datos enriquecidos por contacto:**
- Tier de lealtad (Oro, Plata, Bronce)
- Segmento (Frecuente, Ocasional, Nuevo)
- Litros acumulados, estacion favorita, puntos disponibles
- Fecha de ultima recarga, opt-in WhatsApp
- Historial completo de recargas y canjes

---

## Slide 11: B2C — Dashboard de Inteligencia Comercial

Panel integral con filtros globales por **periodo** (7d, 30d, mes, trimestre, ano, personalizado) y **estacion**.

5 secciones de analisis:

---

## Slide 12: B2C — Seccion Operacion

**5 KPI cards:**
- Litros del periodo
- Venta total (MXN)
- Recargas totales
- Ticket promedio (MXN)
- Estaciones activas

**Volumen por estacion:** Ranking con barras horizontales mostrando litros y numero de recargas por estacion.

**Mix de combustible:** Distribucion Magna / Premium / Diesel con porcentajes y precio promedio por litro.

**Metodo de pago:** Efectivo, Tarjeta de debito, Tarjeta de credito, Transferencia — con porcentaje y monto en MXN.

---

## Slide 13: B2C — Programa de Lealtad

**5 KPI cards:**
- Clientes registrados
- Puntos emitidos (1.5x litros acumulados)
- Puntos canjeados
- Canjes del periodo
- Tasa de canje (%)

**Clientes por tier:** Oro / Plata / Bronce con conteo y porcentaje.

**Segmentacion:** Frecuente / Ocasional / Nuevo.

**Contactabilidad:** % con opt-in WhatsApp, % con email, % con telefono.

**Top productos canjeados:** Ranking con numero de canjes por producto.

---

## Slide 14: B2C — Geografia, Retencion y Tendencias

**Geografia y Alcance:**
- Top 15 codigos postales con mayor concentracion de clientes
- Estacion favorita por cliente — mide lealtad a ubicacion
- Total de codigos postales con presencia

**Retencion y Comportamiento:**
- Actividad de clientes: Activos (<30d), Tibios (30-60d), Frios (60-90d), Inactivos (90d+)
- Nuevos registros del mes
- LTV por tier: litros acumulados promedio, frecuencia de recargas, ticket promedio

**Tendencias:**
- Volumen semanal (litros) — grafico de barras de las ultimas 12 semanas

---

## Slide 15: B2C — Alertas Comerciales (Backend)

El sistema calcula automaticamente alertas accionables:

| Tipo | Alerta |
|------|--------|
| Advertencia | Clientes Oro sin recargar en 15+ dias (riesgo de churn) |
| Advertencia | Estaciones con caida de volumen >15% vs mes anterior |
| Crecimiento | Codigos postales con 5+ nuevos registros en 30 dias |
| Oportunidad | Clientes Bronce con 3,000+ litros (candidatos a subir a Plata) |
| Oportunidad | Tasa de opt-in WhatsApp >= 60% (canal viable para campanas) |

---

## Slide 16: Contactos — Vista Enriquecida

Cada contacto tiene 5 pestanas de informacion:

| Pestana | Contenido |
|---------|-----------|
| **Datos** | Atributos base + custom attributes (tier, segmento, litros, puntos, etc.) |
| **Conversaciones** | Historial completo de interacciones por todos los canales |
| **Notas** | Notas internas del equipo sobre el contacto |
| **Recargas** | Tabla con fecha, litros, estacion, total MXN de cada recarga |
| **Canjes** | Productos canjeados con puntos usados, ordenados por fecha |

Funcionalidades adicionales: merge de contactos duplicados, acciones masivas, segmentos personalizados, filtrado por etiquetas.

---

## Slide 17: Conversaciones Multicanal

Bandeja de entrada unificada con soporte para:

- **WhatsApp Business API** — mensajes, multimedia, plantillas
- **Live Chat** — widget web en tiempo real
- **Email** — integracion de correo
- **API** — canal programatico

**Funcionalidades:**
- Asignacion automatica y manual a agentes/equipos
- Etiquetas, carpetas y vistas personalizadas
- Notas internas entre agentes
- Respuestas predeterminadas (canned responses)
- Macros de accion rapida
- Busqueda global (Cmd+K)
- Mencion de agentes (@)

---

## Slide 18: Campanas

**Live Chat:**
- Campanas proactivas en widget web
- Segmentacion por pagina, tiempo en sitio, comportamiento

**WhatsApp:**
- Envio masivo de mensajes con plantillas aprobadas
- Segmentacion por atributos de contacto
- Programacion de envios

---

## Slide 19: Roadmap — Integracion CISTEM

Proxima fase: conexion con el sistema de operacion de estaciones (CISTEM) via API.

**Datos futuros disponibles:**
- Tiempo promedio de despacho por bomba/estacion
- Utilizacion de bombas (% del tiempo activo)
- Nivel de tanques en tiempo real
- Mermas detectadas por estacion
- Ventas de tienda de conveniencia
- Horas pico por estacion (heatmap)
- Comparativo de rendimiento entre estaciones

Esto convertira el dashboard B2C en un **centro de control operativo completo**.

---

## Slide 20: Resumen Comparativo

| Funcionalidad | B2B | B2C |
|---------------|:---:|:---:|
| Conversaciones multicanal | ✅ | ✅ |
| Contactos enriquecidos | ✅ | ✅ |
| Pipelines Kanban | ✅ | ✅ |
| Campanas (Live Chat + WhatsApp) | ✅ | ✅ |
| 18 modulos de configuracion | ✅ | ✅ |
| Empresas (Companies) | ✅ | — |
| Reportes e Informes | ✅ | — |
| Dashboard Enterprise (Pipeline) | ✅ | — |
| Inteligencia Comercial (Operacion) | — | ✅ |
| Programa de Lealtad | — | ✅ |
| Geografia y Alcance | — | ✅ |
| Retencion y LTV | — | ✅ |
| Alertas Comerciales | — | ✅ |
| Integracion CISTEM (roadmap) | — | ✅ |

---

## Slide 21: Tecnologia

| Componente | Tecnologia |
|------------|------------|
| Backend | Ruby on Rails 7.1 |
| Frontend | Vue 3 + Vite |
| Base de datos | PostgreSQL (JSONB para datos flexibles) |
| Background jobs | Sidekiq + Redis |
| Hosting | Railway (Cloud) |
| Repositorio | GitHub (privado) |
| Base | Chatwoot v4.13.0 (Enterprise) |

**Ventajas arquitecturales:**
- JSONB permite almacenar datos flexibles (recargas, canjes, atributos custom) sin migraciones
- Enterprise overrides para personalizaciones sin afectar el core
- API REST completa para integraciones externas
- Multilenguaje (ES/EN) con i18n

---

## Slide 22: Cierre

**Energy CRM** — Una plataforma, dos mundos de negocio.

- B2B: Cierra mas deals con pipeline inteligente
- B2C: Retiene clientes con inteligencia comercial

Construido para escalar con la operacion de Energy.
