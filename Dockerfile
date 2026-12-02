# =====================================================================
# Imagen Docker de EntradasYa · web  (React + Vite, servida por Nginx)
#
#   docker build -t entradasya-web .
#   docker run --rm -p 8080:8080 entradasya-web      ->  http://localhost:8080
#
# Etapa 1 compila la web con Node. Etapa 2 es solo Nginx (sin Node) sirviendo dist/
# y haciendo de gateway: /api/<servicio>/... va al servicio correspondiente.
# Instrucciones completas en DOCKER.md.
# =====================================================================
ARG NODE_IMAGE=node:22-bookworm-slim
ARG NGINX_IMAGE=nginxinc/nginx-unprivileged:1.29-alpine

# ---------------------------------------------------------------- 1) build
FROM ${NODE_IMAGE} AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY . .
RUN npm run build

# ---------------------------------------------------------------- 2) Nginx
FROM ${NGINX_IMAGE} AS runtime

# Dónde están los servicios. Por defecto, en tu PC (host.docker.internal).
# Con Docker Compose, más adelante, se cambian por el nombre de cada contenedor (ej. auth:3001).
ENV AUTH_UPSTREAM=host.docker.internal:3001 \
    EVENTS_UPSTREAM=host.docker.internal:3002 \
    ORDERS_UPSTREAM=host.docker.internal:3003 \
    PAYMENTS_UPSTREAM=host.docker.internal:3004 \
    TICKETS_UPSTREAM=host.docker.internal:3005 \
    NOTIFICATIONS_UPSTREAM=host.docker.internal:3006 \
    CHECKIN_UPSTREAM=host.docker.internal:3007

# La imagen de Nginx reemplaza las ${VARIABLES} de las plantillas al arrancar.
COPY nginx/default.conf.template /etc/nginx/templates/default.conf.template
COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 8080
HEALTHCHECK --interval=15s --timeout=3s --retries=3 CMD wget -q -O /dev/null http://127.0.0.1:8080/salud || exit 1
