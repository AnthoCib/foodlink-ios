# Relación entre diseño y lógica

## 01 Splash
- Ejecuta `SplashViewModel.iniciar()`.
- Decide onboarding, login, inicio receptor o inicio donante.

## 02 Onboarding
- Controla tres páginas.
- Guarda que el onboarding ya fue completado.

## 03 Login
- Valida identificador obligatorio.
- Valida contraseña de al menos ocho caracteres, con letras y números.
- Guarda la sesión.

## 04 Inicio receptor
- Carga impacto, categorías y alimentos cercanos.

## 05 Explorar
- Búsqueda por texto.
- Categoría, distancia, tipo de donante y distrito.

## 06 Filtros
- Distancia válida entre 1 y 50 km.
- Permite limpiar y aplicar.

## 07 Detalle
- Obtiene la publicación por UUID.
- Control local de favorito.

## 08 Mapa
- Requiere coordenadas válidas.
- Solicita publicaciones cercanas dentro del radio.

## 09 Solicitar donación
- Cantidad mayor a cero y menor o igual a la disponible.
- Beneficiarios mayor a cero.
- Fecha de recojo futura.
- Mensaje máximo de 300 caracteres.

## 10 Mis solicitudes
- Segmentos activas, completadas y canceladas.

## 11 Inicio donante
- Métricas de impacto, publicaciones recientes y solicitudes pendientes.

## 12 Publicar alimento
- Título entre 3 y 80 caracteres.
- Descripción entre 10 y 500 caracteres.
- Cantidad mayor a cero.
- Categoría obligatoria.
- Fecha de vencimiento y recojo futuras.
- Dirección entre 5 y 160 caracteres.
- Entre 1 y 4 imágenes, máximo 5 MB por imagen.

## 13 Solicitudes recibidas
- Listado pendiente/completado.
- Aceptar y rechazar.
- Motivo de rechazo máximo de 250 caracteres.

## 14 Notificaciones
- Filtros todas, solicitudes, donaciones y sistema.
- Marcar como leída.

## 15 Perfil
- Nombre entre 3 y 100 caracteres.
- Correo válido.
- Teléfono entre 7 y 15 dígitos.
- Dirección opcional validada.
