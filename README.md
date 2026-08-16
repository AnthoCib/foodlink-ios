# FoodLink Platform

Plataforma modular para la red inteligente de donación de alimentos.

## Tecnologías

- Backend: Java 21, Spring Boot 4.1, Spring Modulith, Spring Data JPA, Spring Security, Flyway.
- Base de datos: PostgreSQL 16 + PostGIS.
- Administración web: Angular 22, standalone components, signals y rutas lazy.
- Despliegue local: Docker Compose.

## Estructura

```text
foodlink-platform/
├── backend/                 # Maven multimódulo
├── admin-web/               # Angular administrativo
├── deployment/              # Docker y Nginx
├── docs/                    # Arquitectura y scripts de referencia
└── foodlink.code-workspace  # Workspace de VS Code
```

## Inicio rápido con Docker

1. Copia `.env.example` como `.env`.
2. Ejecuta:

```bash
docker compose up --build
```

3. Abre:

- Angular: http://localhost:4200
- Backend: http://localhost:8080/api/v1/health
- Actuator: http://localhost:8080/actuator/health
- PostgreSQL: localhost:5432

## Desarrollo del backend

Requisitos: JDK 21.

```bash
cd backend
mvn clean verify
mvn -pl foodlink-bootstrap -am spring-boot:run
```

En Windows:

```powershell
cd backend
mvn clean verify
mvn -pl foodlink-bootstrap -am spring-boot:run
```

## Desarrollo del frontend

Angular 22 requiere Node 22.22.3 o Node 24.15.0 en adelante. Se incluye `.nvmrc`.

```bash
cd admin-web
npm install
npm start
```

El proxy de desarrollo redirige `/api` hacia `http://localhost:8080`.

## Usuario local del backend

La seguridad básica local usa variables de entorno:

```text
ADMIN_USERNAME=admin
ADMIN_PASSWORD=Admin123*
```

El login Angular incluido es una pantalla base para el futuro JWT. En la siguiente etapa se conectará con el módulo IAM.

## Orden recomendado de implementación

1. IAM y JWT.
2. Organizaciones y direcciones.
3. Catálogos.
4. Publicaciones.
5. Solicitudes y reservas.
6. Entregas y QR.
7. Notificaciones.
8. Auditoría y reportes.
