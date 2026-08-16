# Guía de importación

## IntelliJ IDEA – backend

1. Abre IntelliJ IDEA.
2. Selecciona **Open**.
3. Elige `foodlink-platform/backend/pom.xml`.
4. Selecciona JDK 21.
5. Espera la sincronización Maven.
6. Ejecuta `com.foodlink.FoodLinkApplication` desde el módulo `foodlink-bootstrap`.

Antes de iniciar el backend, levanta PostgreSQL:

```bash
docker compose up database -d
```

## Visual Studio Code – frontend

1. Abre `foodlink.code-workspace`.
2. En una terminal entra a `admin-web`.
3. Usa Node 24.15.0 o una versión admitida por Angular 22.
4. Ejecuta:

```bash
npm install
npm start
```

## Docker completo

Desde la raíz:

```bash
docker compose up --build
```

## Endpoints iniciales

- `GET /api/v1/health`
- `GET /api/v1/public/catalog/categories`
- `GET /api/v1/public/donations`
- `POST /api/v1/admin/donations` con HTTP Basic para desarrollo local.
