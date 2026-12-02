# web en Docker

Imagen de la **web** de EntradasYa. Todavía sin Docker Compose: un contenedor que usa los servicios que corren en tu PC.

- **Etapa 1 (build):** Node instala las dependencias y compila con `npm run build`.
- **Etapa 2:** solo **Nginx** (imagen `nginx-unprivileged`, sin root y sin Node) sirve la carpeta `dist/` en el puerto **8080** y hace de **gateway**: `/api/<servicio>/…` se reenvía al servicio, igual que Vite en desarrollo y Nginx en el servidor. La configuración está en [`nginx/default.conf.template`](nginx/default.conf.template).

## 1. Construir la imagen

```powershell
docker build -t entradasya-web .
```

## 2. Ejecutar

Los servicios tienen que estar corriendo en tu PC (con `dev.ps1 -NoWeb`, o cada uno en su contenedor con `docker run -p <puerto>:<puerto>`).

```powershell
docker run -d --name web -p 8080:8080 entradasya-web
```

Abre **http://localhost:8080**. La cámara del portero funciona en `localhost` aunque sea `http`.

Por defecto la web busca cada servicio en tu PC (`host.docker.internal:3001`, `:3002`, …). Para apuntar uno a otro lugar se cambia su variable, por ejemplo:

```powershell
docker run -d --name web -p 8080:8080 -e EVENTS_UPSTREAM=192.168.1.50:3002 entradasya-web
```

Variables: `AUTH_UPSTREAM`, `EVENTS_UPSTREAM`, `ORDERS_UPSTREAM`, `PAYMENTS_UPSTREAM`, `TICKETS_UPSTREAM`, `NOTIFICATIONS_UPSTREAM`, `CHECKIN_UPSTREAM`. Con Docker Compose serán los nombres de los contenedores (`auth:3001`, …).

## 3. Comprobar

```powershell
docker ps                       # STATUS: Up … (healthy)
docker logs -f web
curl.exe http://localhost:8080/salud
```

En la web, la página **Estado del sistema** muestra qué servicios encuentra.

## 4. Detener y borrar

```powershell
docker stop web
docker rm web
```

> En Linux (sin Docker Desktop) agrega `--add-host=host.docker.internal:host-gateway` al `docker run`.
