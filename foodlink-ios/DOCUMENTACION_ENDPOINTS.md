# Contratos esperados por el proyecto base

Las rutas están centralizadas en `RutasAPI.swift` para poder cambiarlas sin modificar ViewModels ni casos de uso.

| Operación | Método | Ruta predeterminada |
|---|---|---|
| Iniciar sesión | POST | `/api/v1/autenticacion/login` |
| Cerrar sesión | POST | `/api/v1/autenticacion/logout` |
| Categorías | GET | `/api/v1/catalogos/categorias` |
| Buscar publicaciones | GET | `/api/v1/publicaciones` |
| Publicaciones cercanas | GET | `/api/v1/publicaciones/cercanas` |
| Detalle | GET | `/api/v1/publicaciones/{id}` |
| Publicar | POST | `/api/v1/publicaciones` |
| Solicitar | POST | `/api/v1/publicaciones/{id}/solicitudes` |
| Mis solicitudes | GET | `/api/v1/solicitudes/mias` |
| Solicitudes recibidas | GET | `/api/v1/solicitudes/recibidas` |
| Aceptar | POST | `/api/v1/solicitudes/{id}/aceptar` |
| Rechazar | POST | `/api/v1/solicitudes/{id}/rechazar` |
| Notificaciones | GET | `/api/v1/notificaciones` |
| Marcar leída | PATCH | `/api/v1/notificaciones/{id}/leer` |
| Perfil | GET/PUT | `/api/v1/usuarios/me` |

## Respuesta estándar esperada

```json
{
  "exito": true,
  "mensaje": "Operación realizada correctamente",
  "datos": {},
  "errores": [],
  "fecha": "2026-07-17T20:00:00Z",
  "trazaId": "abc-123"
}
```

## Importante

El envío de imágenes está modelado, validado y disponible en el ViewModel, pero el repositorio remoto deja pendiente el `multipart/form-data`, porque debe ajustarse al endpoint definitivo del backend.
