# Arquitectura

El backend es un monolito modular. Cada contexto de negocio es un módulo Maven independiente y conserva sus capas:

```text
api -> application -> domain
              ^
              |
        infrastructure
```

## Reglas

- Los controladores solo invocan puertos de entrada o casos de uso.
- El dominio no depende de Spring MVC, JPA ni proveedores externos.
- Infrastructure implementa puertos definidos por application/domain.
- Un módulo no importa entidades JPA de otro módulo.
- Los efectos secundarios se preparan para comunicación por eventos.
- Cada módulo es propietario de sus migraciones y tablas.

## Módulos

- shared-kernel: tipos técnicos comunes.
- iam: identidad, acceso y JWT.
- organization: organizaciones, miembros, documentos y direcciones.
- catalog: categorías y unidades.
- donation: publicaciones y disponibilidad.
- reservation: solicitudes y reservas.
- fulfillment: recojo, QR y entregas.
- notification: notificaciones y dispositivos.
- trust: incidencias y valoraciones.
- audit: trazabilidad.
- reporting: dashboard y reportes.
- bootstrap: ensamblaje y arranque.
