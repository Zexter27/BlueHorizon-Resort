# Imagen de producción de la API de BlueHorizon Resort.
# Node 24: el proyecto requiere Node >= 22.12 (package.json) porque varias
# dependencias de Nest se distribuyen solo como módulos ES.

# --- Etapa 1: compilación (incluye dependencias de desarrollo)
FROM node:24-alpine AS builder

WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build

# --- Etapa 2: ejecución (solo dependencias de producción)
FROM node:24-alpine AS runner

# Zonas horarias del sistema, para que TZ=America/Bogota se aplique siempre.
RUN apk add --no-cache tzdata

WORKDIR /app

ENV NODE_ENV=production

COPY package*.json ./
RUN npm ci --omit=dev && npm cache clean --force

# dist incluye las plantillas de correo (assets de nest-cli.json) y el script
# de datos de demostración (node dist/database/semilla/semilla.js).
COPY --from=builder /app/dist ./dist

# Sin privilegios de root.
USER node

# Render asigna el puerto en la variable PORT; 3000 es el valor por defecto.
EXPOSE 3000

CMD ["node", "dist/main.js"]
