# Deploy a Railway — CRM Energy (Chatwoot fork)

Guia para desplegar el CRM en Railway para pruebas del equipo comercial, con los datos de demo.
Estrategia acordada: subir con datos de demo ahora (restaurar dump), y despues limpiar la BD para que el equipo cargue su data real.

Fecha: 28 de julio de 2026.

## Estado (ya preparado)

- Codigo commiteado en la rama `energy/commercial-crm` (commit `d1b86b7a4`), con lint/hooks pasando.
- `SECRET_KEY_BASE` generado (ver mas abajo; guardar como variable en Railway).
- Dump de la BD demo: `sql/energychatwoot_demo.sql` (684 KB, incluye extension `vector`/pgvector; se removio `pg_stat_statements` que no usa la app).
- Chatwoot ya trae `docker/Dockerfile` (Ruby 3.4.4) y `Procfile` (`release`, `web`, `worker`). Railway construye desde ahi.

## Paso 0 — Subir el codigo a GitHub

Los cambios estan commiteados localmente pero NO pusheados. Opciones:
- Pushear la rama: `git push origin energy/commercial-crm` (requiere token/credencial valida; rotar el token viejo primero).
- Luego, en Railway, conectar el repo `energyagil/energychatwoot` y elegir esa rama para el deploy.

## Paso 1 — Crear el proyecto y los servicios en Railway

Se necesitan 4 piezas:

1. **PostgreSQL con pgvector.** IMPORTANTE: el Postgres normal de Railway puede no traer la extension `vector`. Chatwoot la requiere (sus migraciones la activan). Usar la plantilla/imagen de Postgres con pgvector (por ejemplo `pgvector/pgvector`), o habilitar la extension en el Postgres de Railway. Sin pgvector, ni el restore ni las migraciones funcionan.
2. **Redis** (plugin de Railway). Para Sidekiq y ActionCable.
3. **Servicio Web** — desde el repo (Dockerfile). Start command por defecto del Procfile (`web`).
4. **Servicio Worker** — otro servicio desde el MISMO repo/imagen, con start command: `bundle exec sidekiq -C config/sidekiq.yml`. Indispensable para los jobs nocturnos (semaforo/salud, antifraude, notificaciones).

## Paso 2 — Restaurar el dump (antes del primer deploy del Web)

Orden recomendado para evitar conflictos con el seed por defecto de Chatwoot:
1. Provisionar el Postgres (con pgvector).
2. Restaurar el dump en ese Postgres ANTES de que el servicio web corra su `release`:
   - Con Railway CLI: `railway run --service <Postgres> psql $DATABASE_URL < sql/energychatwoot_demo.sql`
   - O con la connection string publica del Postgres: `psql "<DATABASE_PUBLIC_URL>" < sql/energychatwoot_demo.sql`
3. Desplegar el servicio Web. El `release` (`rails db:chatwoot_prepare`) correra `db:migrate` = no-op (el schema ya esta al dia) y no re-siembra porque ya hay cuentas.

Alternativa (si el restore da problemas de version/extension): NO restaurar, dejar que el `release` cree el schema con migraciones y luego correr los seeds:
`railway run --service <Web> bundle exec rails runner db/seeds/energy_b2b_financials.rb` (y los demas seeds de `db/seeds/energy_*`).

## Paso 3 — Variables de entorno (servicio Web y Worker)

Base:
- `SECRET_KEY_BASE` = 9eaeafc798b3ff7ddfb9e9d0bb18b2e197f953043fcca8ccce16c20e6aba846b29cc56d792acbfd28008244a6bf4e77e5ddc68b45ac00019e5bad4db51ab8395
- `RAILS_ENV` = production
- `NODE_ENV` = production
- `INSTALLATION_ENV` = docker
- `FRONTEND_URL` = https://<dominio-de-railway>  (el dominio publico del servicio Web)
- `RAILS_LOG_TO_STDOUT` = true
- `LOG_LEVEL` = info
- `DEFAULT_LOCALE` = es
- `ENABLE_ACCOUNT_SIGNUP` = false
- `RAILS_MAX_THREADS` = 5
- `WEB_CONCURRENCY` = 1

Base de datos (referencias a las variables del plugin Postgres de Railway):
- `POSTGRES_HOST` = ${{Postgres.PGHOST}}
- `POSTGRES_PORT` = ${{Postgres.PGPORT}}
- `POSTGRES_USERNAME` = ${{Postgres.PGUSER}}
- `POSTGRES_PASSWORD` = ${{Postgres.PGPASSWORD}}
- `POSTGRES_DATABASE` = ${{Postgres.PGDATABASE}}

Redis:
- `REDIS_URL` = ${{Redis.REDIS_URL}}

Correo (opcional para demo; necesario para reset de contrasena / emails reales):
- `MAILER_SENDER_EMAIL`, `SMTP_ADDRESS`, `SMTP_PORT`, `SMTP_USERNAME`, `SMTP_PASSWORD`, `SMTP_AUTHENTICATION`, `SMTP_DOMAIN`

Almacenamiento de archivos: por ahora efimero (default `local`). Los adjuntos/avatares subidos no persisten entre deploys. Para persistencia futura: `ACTIVE_STORAGE_SERVICE=amazon` + credenciales S3/R2.

El servicio Worker necesita las MISMAS variables (usar variables compartidas del proyecto o referencias).

## Paso 4 — Verificar

1. Abrir el dominio del servicio Web; debe cargar el login de Chatwoot.
2. Entrar con un usuario del dump (los del equipo, o crear/ajustar uno). Nota: `claude-test@energy.local` existe en el dump; conviene quitarlo o cambiar su contrasena antes de exponer.
3. Revisar que el Worker este corriendo (logs de Sidekiq) para que se generen alertas/notificaciones.
4. Probar las funciones: Empresas (semaforo/salud), Inbox (campanita), Flotillas, Alertas, Contactos (Energy Club + puntos), buscador de folio.

## Gotchas

- **pgvector es obligatorio.** Es el punto de falla mas comun.
- **Disco efimero:** archivos subidos no persisten (aceptado para demo).
- **Worker separado:** sin el servicio Sidekiq, no hay jobs (ni alertas ni notificaciones nuevas).
- **Costo:** Web + Worker + Postgres + Redis; probablemente requiera plan Hobby de Railway.
- **SECRET_KEY_BASE** debe ser estable (no regenerarlo entre deploys) o se invalidan sesiones/cookies.
- **Build:** el build de assets (Vite) puede consumir memoria; si el build falla por memoria, subir los recursos de build.

## Despues (limpieza para produccion)

Cuando el equipo vaya a cargar su data real: limpiar por completo la BD (recrear/vaciar) y dejar solo la(s) cuenta(s) y usuarios reales. La estructura (migraciones + custom attribute Energy Club + modelos comerciales) se mantiene; solo se elimina la data mock/demo.
