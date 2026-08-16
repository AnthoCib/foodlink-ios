# FoodLink — Proyecto base Swift en español

Este repositorio separa la lógica reutilizable de la interfaz iOS:

- **FoodLinkCore**: paquete Swift compatible con Windows, Linux y macOS. Contiene modelos, validaciones, casos de uso, networking, repositorios, mocks y ViewModels.
- **FoodLinkApp**: plantilla UIKit para generar el proyecto Xcode en una Mac mediante XcodeGen. La interfaz gráfica se completa con Storyboards y Auto Layout.

## Toolchain y validación

El proyecto requiere una instalación completa de Xcode. En esta máquina,
`xcode-select` puede apuntar a Command Line Tools; usa `DEVELOPER_DIR` sin
modificar la selección global:

```bash
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
```

Desde `FoodLinkCore`:

```bash
swift test
```

Desde `FoodLinkApp`:

```bash
xcodebuild \
  -project FoodLinkApp.xcodeproj \
  -scheme FoodLinkApp \
  -sdk iphonesimulator \
  CODE_SIGNING_ALLOWED=NO \
  build
```

El archivo `project.yml` y el `.xcodeproj` describen el mismo target, paquete
local, recursos y configuración base. No es necesario regenerar el proyecto
para compilar. Si se usa XcodeGen en el futuro, inspecciona el diff completo de
`project.pbxproj` antes de conservarlo y no reemplaces `Main.storyboard`.

## Flujo recomendado

### En Windows

```powershell
cd FoodLinkCore
swift build
swift test
```

Trabaja aquí en reglas, validaciones, consumo REST, repositorios y ViewModels.

### En la Mac de Cibertec

1. Instala Xcode y XcodeGen.
2. Abre Terminal en `FoodLinkApp`.
3. Abre el proyecto existente:

```bash
open FoodLinkApp.xcodeproj
```

4. Ejecuta primero la aplicación con datos mock.

## Pantallas cubiertas

## GitHub Actions / iOS CI

Cada push o pull request relevante puede ejecutar en GitHub:

```text
GitHub
  ↓
macOS runner
  ├─ swift test
  └─ xcodebuild iOS Simulator
```

El resultado se consulta en la pestaña Actions del repositorio.

## Firebase opcional: Firestore y Realtime Database

El modo oficial continúa siendo `MOCK`. La infraestructura Firebase queda
aislada en `FoodLinkApp/App/ServiciosIOS/` y no reemplaza los repositorios mock.

Firestore usa las colecciones `demo_publicaciones` y `demo_solicitudes` para
una futura demostración de publicación, solicitud y cambio de estado. Realtime
Database usa `demo_actividad/{usuarioId}` únicamente para actividad efímera:
`online`, `rol`, `ultimaAccion` y `fecha`.

Para habilitarlo en una Mac: registra `com.foodlink.app` en Firebase Console,
descarga `GoogleService-Info.plist`, agrégalo al target `FoodLinkApp`, habilita
Cloud Firestore y Realtime Database, y configura reglas autenticadas y
restringidas. No uses reglas abiertas como configuración definitiva ni
versiones secretos en Git. Sin el plist, la app continúa funcionando en MOCK.

1. Splash
2. Onboarding
3. Inicio de sesión
4. Inicio receptor
5. Explorar / catálogo
6. Filtros
7. Detalle del alimento
8. Mapa con pines
9. Solicitar donación
10. Mis solicitudes
11. Inicio donante
12. Publicar alimento
13. Solicitudes recibidas
14. Notificaciones
15. Perfil

## Configuración del backend

La URL base y las rutas se encuentran en:

```text
FoodLinkCore/Sources/FoodLinkCore/Datos/Red/ConfiguracionAPI.swift
FoodLinkCore/Sources/FoodLinkCore/Datos/Red/RutasAPI.swift
```

Antes de conectar el backend, confirma los nombres definitivos de endpoints y la forma exacta del JSON en Swagger/OpenAPI.

## Credenciales de demostración

Mientras `AppConfig.dataMode` sea `.mock`, utiliza estas cuentas locales. No son
secretos ni realizan llamadas al backend:

- Receptor: `maria@foodlink.pe` / `Receptor123`
- Donante: `juan@foodlink.pe` / `Donante123`
