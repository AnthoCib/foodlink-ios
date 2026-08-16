# FoodLink Backend — estructura estilo CapiMovil

Backend Spring Boot organizado igual que el proyecto CapiMovil: un paquete raíz `com.foodlink.app` y módulos funcionales directos. Cada módulo utiliza paquetes simples como `controller`, `domain`, `dto`, `repository`, `service` y `mapper`.

## Tecnologías

- Java 21
- Spring Boot 3.4.5
- Spring Web y `ResponseEntity`
- Spring Data JPA / Hibernate
- Spring Security + JWT
- Jakarta Validation
- Lombok
- MapStruct
- PostgreSQL + PostGIS
- Flyway
- Swagger / OpenAPI
- Actuator
- JUnit 5, Mockito, Testcontainers, ArchUnit y JaCoCo

## Estructura principal

```text
com.foodlink.app
├── FoodLinkApplication.java
├── auth
│   ├── controller
│   ├── domain
│   ├── dto
│   ├── repository
│   ├── security
│   └── service
├── usuario
│   ├── controller
│   ├── domain
│   ├── dto
│   ├── repository
│   └── service
├── categoria
│   ├── controller
│   ├── domain
│   ├── dto
│   ├── mapper
│   ├── repository
│   └── service
├── unidadmedida
├── publicacion
├── solicitud
├── entrega
├── notificacion
├── auditoria
├── admin
├── config
└── shared
    ├── domain
    ├── exception
    ├── filter
    ├── mapper
    ├── response
    ├── security
    └── service
```

## Convención de clases

Ejemplo del módulo publicación:

```text
publicacion/controller/PublicacionController.java
publicacion/domain/Publicacion.java
publicacion/domain/EstadoPublicacion.java
publicacion/dto/PublicacionRequest.java
publicacion/dto/PublicacionResponse.java
publicacion/repository/PublicacionRepository.java
publicacion/service/PublicacionService.java
publicacion/service/PublicacionVencimientoJob.java
```

La autenticación sigue la misma convención de CapiMovil:

```text
auth/controller/AuthController.java
auth/dto/LoginRequest.java
auth/dto/LoginResponse.java
auth/security/CustomUserDetailsService.java
auth/security/JwtAuthenticationFilter.java
auth/security/JwtService.java
auth/security/SecurityConfig.java
auth/service/AuthService.java
```

## Interfaz CRUD genérica

`shared/service/ICRUD.java` define operaciones reutilizables para módulos de mantenimiento:

```java
public interface ICRUD<C, U, R, ID> {
    R crear(C request);
    R actualizar(ID id, U request);
    R obtenerPorId(ID id);
    Page<R> listar(Pageable pageable);
    void eliminar(ID id);
}
```

Actualmente la implementan `CategoriaService` y `UnidadMedidaService`.

## Funcionalidades básicas incluidas

- Registro, login por username o correo, refresh token y logout.
- Consulta y actualización del perfil autenticado.
- Roles `ADMINISTRADOR`, `DONANTE` y `RECEPTOR`.
- CRUD de categorías y unidades de medida.
- Publicaciones de alimentos, moderación, búsqueda y cercanía con PostGIS.
- Solicitudes, reservas, aceptación, rechazo y expiración.
- Coordinación y confirmación de entregas.
- Notificaciones internas.
- Dashboard y gestión administrativa.
- Auditoría, respuesta estándar, validaciones y manejo global de errores.

## Importar en Spring Tools Suite

1. Descomprime el proyecto.
2. En STS selecciona `File > Import`.
3. Elige `Maven > Existing Maven Projects`.
4. Selecciona la carpeta `foodlink-backend-capimovil-style`.
5. Espera que Maven descargue las dependencias.
6. Ejecuta `FoodLinkApplication` como `Spring Boot App`.

## Base de datos local

```bash
docker compose up -d postgres
```

Después ejecuta el backend desde STS. Swagger estará disponible en:

```text
http://localhost:8080/swagger-ui.html
```

Usuario inicial:

```text
username: admin
correo: admin@foodlink.pe
contraseña: Admin123*
```
