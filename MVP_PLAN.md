# MVP_PLAN — FoodLink iOS

Plan vivo reconstruido con la auditoría verificada desde `/Users/damii/Documents/foodlink-platform`. El código actual es la fuente de verdad. `foodlink-backend` es referencia de solo lectura y `admin-web` queda fuera de alcance (no existe en este checkout).

Estados: `PENDIENTE`, `EN PROGRESO`, `COMPLETADO`.

Objetivo mínimo: demostrar dos recorridos estables. El receptor inicia sesión, explora, abre un detalle, solicita y consulta su solicitud. El donante inicia sesión, publica, consulta solicitudes recibidas y acepta o rechaza. El modo mock sin red es la prioridad y contingencia de exposición.

---

# FASE 0 - Compilación y estabilidad

## F0.1 — Verificar FoodLinkCore

- Estado: `COMPLETADO`
- Archivos: `foodlink-ios/FoodLinkCore/Package.swift`, `Sources/**`, `Tests/**`.
- Objetivo: confirmar compilación y pruebas del paquete actual.
- Dependencias: Xcode completo mediante `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`.
- Criterio de aceptación: `swift test` devuelve código 0.
- Pruebas: ejecución de FASE 0 del 15-08-2026 con Xcode 26.3 y Swift 6.2.4: 14 tests, 0 fallos, código 0.

## F0.2 — Verificar FoodLinkApp

- Estado: `COMPLETADO`
- Archivos: `foodlink-ios/FoodLinkApp/FoodLinkApp.xcodeproj`, `App/**`, FoodLinkCore.
- Objetivo: confirmar compilación para simulador sin firma.
- Dependencias: Xcode completo y paquete local resoluble.
- Criterio de aceptación: `xcodebuild -sdk iphonesimulator CODE_SIGNING_ALLOWED=NO build` devuelve código 0.
- Pruebas: ejecución de FASE 0 del 15-08-2026 con DerivedData en `/private/tmp/FoodLinkPhase0DerivedData`; código 0. `xcodebuild` solo informó la selección automática entre varios simuladores disponibles.

## F0.3 — Resolver fuentes duplicadas

- Estado: `COMPLETADO`
- Archivos: `Controladores/InicioDonanteViewController.swift`, variantes duplicadas eliminadas, `Controladores/.swift` eliminado, `Aplicacion/CasosUso/.swift` y `.txt` eliminados, `App/ServiciosIOS/AlmacenPreferenciasUserDefaults.swift` eliminado, `project.yml`, `project.pbxproj`.
- Objetivo: conservar una sola declaración por tipo y alinear membresía Xcode/XcodeGen.
- Dependencias: F0.1 y F0.2 como línea base.
- Criterio de aceptación: no quedan tipos duplicados ni archivos ocultos con implementación.
- Pruebas: búsqueda de nombres y contenidos duplicados sin hallazgos residuales; revisión manual de Sources en `project.pbxproj` frente al disco; `swift test` (14/14) y build iOS (código 0). `xcodegen generate` no se ejecutó.

## F0.4 — Documentar toolchain y ampliar regresión mínima

- Estado: `COMPLETADO`
- Archivos: `foodlink-ios/README.md`, `FoodLinkCore/Tests/FoodLinkCoreTests/AutenticacionTests.swift`, `PublicacionesTests.swift`, `SolicitudesTests.swift`.
- Objetivo: hacer reproducibles build/tests y cubrir solicitud, publicación, respuesta y ruta inicial.
- Dependencias: F0.3 y comportamiento crítico ya presente en FoodLinkCore.
- Criterio de aceptación: comandos documentados funcionan desde terminal nueva y existen tests de los flujos críticos.
- Pruebas: se verificó que `xcode-select -p` apunta a CommandLineTools y se documentó el uso explícito de `DEVELOPER_DIR`; los comandos documentados pasaron con 14 tests y build de simulador exitoso.

---

# FASE 1 - Login y sesión

## F1.1 — Conectar Splash con la ruta inicial

- Estado: `COMPLETADO`
- Archivos: `SplashViewController.swift`, `SplashOnboardingViewModels.swift`, `AutenticacionCasosUso.swift`, `AppDependencies.swift`, `SceneDelegate.swift`, `CoordinadorAplicacion.swift`, `StoryboardRouter.swift`.
- Objetivo: sustituir el segue incondicional por resolución basada en preferencias y sesión.
- Dependencias: F0.3.
- Criterio de aceptación: Splash abre onboarding, login, receptor o donante según el estado real.
- Pruebas: tests automatizados de onboarding pendiente, login sin sesión y restauración de ambos roles; revisión de inyección desde `SceneDelegate`; build de storyboard/app para simulador con código 0.

## F1.2 — Completar onboarding mínimo

- Estado: `COMPLETADO`
- Archivos: `OnboardingViewController.swift`, `SplashOnboardingViewModels.swift`, `Persistencia/AlmacenPreferenciasUserDefaults.swift`, conexiones existentes del storyboard.
- Objetivo: usar el ViewModel, continuar/omitir y persistir finalización.
- Dependencias: F1.1.
- Criterio de aceptación: onboarding completado no reaparece al relanzar.
- Pruebas: tests de completar las tres páginas y omitir verifican `onboardingCompletado`; resolución posterior con preferencia completada abre login. Outlets/actions existentes verificados mediante inspección y compilación del storyboard.

## F1.3 — Consolidar login mock y persistencia

- Estado: `COMPLETADO`
- Archivos: `InicioSesionViewController.swift`, `InicioSesionViewModel.swift`, `RepositorioAutenticacionMock.swift`, `AutenticacionCasosUso.swift`, `AlmacenSesionCoreData.swift`, `UIViewController+FoodLink.swift`, `AutenticacionTests.swift`, `README.md`.
- Objetivo: definir accesos receptor/donante, restaurar sesión y limpiar al salir.
- Dependencias: F1.1.
- Criterio de aceptación: accesos reproducibles; relanzar conserva rol; logout vuelve a login y elimina sesión.
- Pruebas: correo vacío/inválido, contraseña vacía/inválida, credenciales incorrectas, ambos roles, bloqueo de doble autenticación, restauración de ambos roles, logout y ausencia de restauración posterior. Suite completa: 24 tests, 0 fallos; build iOS Simulator: código 0.

---

# FASE 2 - Navegación por rol

## F2.1 — Unificar dependencias de arranque

- Estado: `PENDIENTE`
- Archivos: `SceneDelegate.swift`, `AppDependencies.swift`, `CoordinadorAplicacion.swift`.
- Objetivo: eliminar el contenedor aislado de SceneDelegate y compartir sesión, preferencias y estado mock.
- Dependencias: F0.3.
- Criterio de aceptación: coordinador y ViewControllers usan el mismo contenedor.
- Pruebas: comprobar que publicación/solicitud y sesión son visibles entre pantallas.

## F2.2 — Hacer efectivo CoordinadorAplicacion

- Estado: `PENDIENTE`
- Archivos: `CoordinadorAplicacion.swift`, `SceneDelegate.swift`, controladores de acceso, `StoryboardRouter.swift`.
- Objetivo: usar las dependencias recibidas y establecer un único responsable de la ruta inicial.
- Dependencias: F1.1 y F2.1.
- Criterio de aceptación: `dependencias` deja de estar sin usar y no existen rutas paralelas.
- Pruebas: instalación limpia, sesión restaurada y logout.

## F2.3 — Centralizar IDs y validar tabs

- Estado: `PENDIENTE`
- Archivos: `StoryboardContract.swift`, `StoryboardRouter.swift`, login, splash, controladores Inicio y `Main.storyboard` solo para verificación/conexión manual.
- Objetivo: usar constantes/router y asegurar las tres pestañas correctas por rol.
- Dependencias: F2.2.
- Criterio de aceptación: receptor ve Inicio/Explorar/Solicitudes; donante Inicio/Publicar/Solicitudes; sin literales dispersos.
- Pruebas: búsqueda estática y recorrido manual de ambos roles.

---

## Estado real de FASE 2

F2.1, F2.2 y F2.3 estan implementadas. La composicion de ambas tab bar,
las rutas de Login/Splash/logout, la seleccion de tabs y la proteccion contra
roles no soportados quedaron revisadas estaticamente. La ejecucion de `swift
test`, `xcodebuild` y el recorrido manual queda pendiente en macOS con Xcode,
porque este checkout se esta validando desde Windows y esas herramientas no
estan disponibles.

# FASE 3 - Flujo Receptor

## F3.1 — Reparar Solicitar donación

- Estado: `PENDIENTE`
- Archivos: `SolicitarDonacionViewController.swift`, `SolicitudesViewModels.swift`, `SolicitudesCasosUso.swift`, `Validador.swift`.
- Objetivo: transferir cantidad, beneficiarios, fecha y notas al ViewModel.
- Dependencias: F0.3.
- Criterio de aceptación: una solicitud válida se crea, confirma y aparece en Mis solicitudes.
- Pruebas: vacíos, cero, exceso de disponibilidad, beneficiarios, fecha y notas.

## F3.2 — Validar Explorar → Detalle → Solicitar

- Estado: `PENDIENTE`
- Archivos: `ExplorarViewController.swift`, `DetalleAlimentoViewController.swift`, `SolicitarDonacionViewController.swift`, `StoryboardContract.swift`.
- Objetivo: conservar correctamente publicación e ID entre escenas.
- Dependencias: F3.1 y F2.3.
- Criterio de aceptación: cada fila abre el detalle correcto y el formulario recibe cantidad/unidad correctas.
- Pruebas: varias publicaciones, volver/reabrir y ausencia controlada de datos.

## F3.3 — Estabilizar solicitudes e Inicio receptor

- Estado: `PENDIENTE`
- Archivos: `MisSolicitudesViewController.swift`, `InicioReceptorViewController.swift`, ViewModels y repositorios mock correspondientes.
- Objetivo: mostrar la solicitud creada, segmentar estados y actualizar métricas.
- Dependencias: F3.1 y F2.1.
- Criterio de aceptación: nueva solicitud en Activas; segmentos y métricas coherentes al volver.
- Pruebas: vacío, una/varias solicitudes, segmentos y cambio de tab.

## F3.4 — Decidir filtros y mapa

- Estado: `PENDIENTE`
- Archivos: `ControladoresStoryboard.swift`, ViewModels de filtros/mapa y storyboard.
- Objetivo: incluirlos solo si son requisito; evitar shells accesibles.
- Dependencias: alcance académico y F3.2.
- Criterio de aceptación: decisión documentada y ninguna pantalla vacía en el guion.
- Pruebas: navegación de lo incluido o ausencia de accesos.

---

## Estado real de FASE 3

F3.1, F3.2 y F3.3 quedan `COMPLETADO`: Inicio receptor usa el estado mock
compartido, Explorar conserva la publicaciÃ³n seleccionada, Detalle transfiere
la misma publicaciÃ³n al formulario, Solicitar valida y crea la solicitud, y
Mis solicitudes la muestra en Activas. F3.4 queda `COMPLETADO` como decisiÃ³n
de alcance: filtros avanzados y mapa no son necesarios para el recorrido
principal de esta fase. La validaciÃ³n visual completa en Simulator queda
pendiente; GitHub Actions valida los tests de Core y el build de FoodLinkApp.

# FASE 4 - Flujo Donante

## F4.1 — Estabilizar Publicar alimento mock

- Estado: `PENDIENTE`
- Archivos: `PublicarAlimentoViewController.swift`, `PublicarAlimentoViewModel.swift`, caso de uso y repositorio mock.
- Objetivo: publicar y reflejar el alimento en el estado compartido.
- Dependencias: F2.1 y F2.3.
- Criterio de aceptación: confirma, limpia formulario y aparece en Explorar.
- Pruebas: límites de formulario y publicación válida.

## F4.2 — Alinear categorías y unidades mock

- Estado: `PENDIENTE`
- Archivos: `PublicarAlimentoViewController.swift`, `DatosMock.swift`, modelos/repositorio mock.
- Objetivo: eliminar UUID y nombres contradictorios.
- Dependencias: F4.1.
- Criterio de aceptación: cada opción visible crea una publicación coherente.
- Pruebas: categorías/unidades usadas en la exposición.

## F4.3 — Estabilizar solicitudes recibidas e Inicio donante

- Estado: `PENDIENTE`
- Archivos: `SolicitudesRecibidasViewController.swift`, implementación definitiva de Inicio donante, ViewModels y repositorio mock.
- Objetivo: listar, aceptar/rechazar y actualizar métricas.
- Dependencias: F3.1, F2.1 y F0.3.
- Criterio de aceptación: las acciones actualizan listas; no se repiten en solicitudes resueltas; métricas coherentes.
- Pruebas: aceptar, rechazar con/sin motivo, repetir, vacío y cambio de tab.

## F4.4 — Definir el final demostrable

- Estado: `COMPLETADO`
- Archivos: documentación del alcance final del flujo mock.
- Objetivo: cerrar el MVP cuando el receptor observa el estado actualizado tras la respuesta del donante.
- Dependencias: requisito académico y F4.3.
- Criterio de aceptación: final aprobado y guion coherente.
- Pruebas: recorrido completo hasta el punto acordado.

---

## Estado real de FASE 4

F4.1, F4.2 y F4.3 quedan `COMPLETADO`: Publicar alimento copia los campos
del formulario, usa las categorÃ­as del catÃ¡logo mock, evita doble toque y
guarda publicaciones disponibles en el estado compartido. Las solicitudes
recibidas se filtran por publicaciones conocidas, permiten aceptar/rechazar,
guardan el motivo de rechazo y bloquean una segunda resoluciÃ³n. Inicio donante
usa los conteos actuales del estado compartido. F4.4 queda `COMPLETADO`: el punto
final demostrable del MVP es donante publica → receptor ve la publicación → receptor
solicita → donante recibe y acepta o rechaza → receptor observa el estado actualizado.
FASE 4 fue validada por GitHub Actions en runner macOS: tests de FoodLinkCore y
compilación de FoodLinkApp para iOS Simulator en estado PASS.

Quedan fuera de este MVP y se documentan como mejoras futuras: confirmación física
de entrega, código QR, firma, código de entrega, chat, tracking posterior y cierre
logístico de la donación.

# FASE 5 - Backend

## F5.1 — Auditar contrato real

- Estado: `COMPLETADO`
- Archivos: `RutasAPI.swift`, `RepositoriosRemotos.swift`, DTO/modelos iOS; controladores/DTO backend en lectura.
- Objetivo: identificar incompatibilidades antes de activar `.remote`.
- Dependencias: ninguna.
- Criterio de aceptación: rutas, métodos, páginas y modelos incompatibles identificados.
- Pruebas: contraste verificado: categorías, home, paginación, aceptar/rechazar, logout y DTO no coinciden.

## F5.2 — Adaptar autenticación remota

- Estado: `PENDIENTE`
- Archivos: repositorio remoto de autenticación, DTO, `Usuario.swift`, cliente HTTP y almacén de sesión.
- Objetivo: mapear `LoginResponse`/`UsuarioResponse`, roles y logout con refresh token.
- Dependencias: Fase 1 estable y backend disponible.
- Criterio de aceptación: login/logout reales funcionan para ambos roles.
- Pruebas: fixtures reales, 401, roles múltiples y logout.

## F5.3 — Adaptar publicaciones y catálogos

- Estado: `PENDIENTE`
- Archivos: `RutasAPI.swift`, repositorio remoto, DTO/mappers y formulario Publicar.
- Objetivo: usar `/categorias`, `/unidades-medida`, paginación y campos reales.
- Dependencias: F5.2.
- Criterio de aceptación: listar, detallar y publicar contra backend.
- Pruebas: páginas, catálogos, publicación y consulta posterior.

## F5.4 — Adaptar solicitudes e inicios

- Estado: `PENDIENTE`
- Archivos: repositorio remoto, `SolicitudesDTO.swift`, modelos, rutas y casos de uso Inicio.
- Objetivo: usar `cantidadSolicitada`, páginas, `PATCH` y reemplazar endpoints `/inicio/*` inexistentes.
- Dependencias: F5.2 y F5.3.
- Criterio de aceptación: crear/listar/responder y ambos home funcionan con endpoints reales.
- Pruebas: fixtures, recorrido cruzado remoto, usuario nuevo y sesión expirada.

## F5.5 — Configurar URL, red y tokens seguros

- Estado: `PENDIENTE`
- Archivos: `AppConfig.swift`, `Info.plist`, `AppDependencies.swift`, almacenes Core Data/Keychain.
- Objetivo: usar `FOODLINK_API_BASE_URL`, conectividad controlada y Keychain sin secretos.
- Dependencias: F5.2.
- Criterio de aceptación: backend accesible desde destino previsto y tokens fuera de Core Data.
- Pruebas: simulador/LAN si aplica, URL inválida, sin red y ciclo Keychain.

---

# FASE 6 - Firebase mínimo

## F6.1 — Confirmar requisito

- Estado: `COMPLETADO`
- Archivos: requisitos académicos.
- Objetivo: definir el producto Firebase obligatorio y evitar alcance innecesario.
- Dependencias: confirmación académica.
- Criterio de aceptación: capacidad y escenario documentados, o fase diferida explícitamente.
- Pruebas: revisión de rubric/confirmación responsable.

## F6.2 — Integrar Core y capacidad mínima

- Estado: `EN PROGRESO`
- Archivos: proyecto Xcode, `AppDelegate.swift`, `AnalyticsFoodLink.swift`, `project.yml` y configuración de Firebase.
- Objetivo: inicializar Firebase Analytics de forma opcional y registrar eventos mínimos sin credenciales ni datos sensibles.
- Dependencias: F6.1 y F0.3.
- Criterio de aceptación: app compila/inicia y la capacidad acordada funciona o falla controladamente.
- Pruebas: build, arranque, permisos aceptado/denegado y prueba real.

---

## Estado real de FASE 6

Firebase no estaba configurado inicialmente: no existían FirebaseCore,
FirebaseAnalytics ni `GoogleService-Info.plist`. Se agregó Firebase Analytics
como dependencia SPM y una abstracción iOS que inicializa Firebase una sola vez
desde `AppDelegate`. Si el plist no está en el bundle, Analytics queda inactivo
y el modo mock continúa funcionando. Se registran `login_foodlink`,
`publicacion_creada`, `solicitud_creada`, `solicitud_aceptada` y
`solicitud_rechazada` con parámetros no sensibles. La configuración real del
proyecto Firebase y la validación de eventos en dispositivo quedan pendientes.

Para habilitarlo, se debe agregar desde Firebase Console el
`GoogleService-Info.plist` correspondiente a `com.foodlink.app`, incorporarlo
al target `FoodLinkApp` en Xcode y conservarlo fuera del repositorio si contiene
configuración que el proyecto no deba versionar. CI puede continuar compilando
sin ese archivo porque la inicialización es opcional.

# FASE 7 - Storyboard

## F7.1 — Sincronizar contrato e IDs

- Estado: `COMPLETADO`
- Archivos: `StoryboardContract.swift`, `StoryboardRouter.swift`, `Main.storyboard`.
- Objetivo: centralizar `irAOnboarding`/`irALogin` y evitar segues relevantes anónimos.
- Dependencias: Fases 1 y 2.
- Criterio de aceptación: código y storyboard coinciden; no hay literales dispersos.
- Pruebas: `rg`, build e `ibtool`.

## F7.2 — Verificar conexiones y estados visuales

- Estado: `EN PROGRESO`
- Archivos: ViewControllers incluidos, componentes y `Main.storyboard` mediante conexiones manuales puntuales.
- Objetivo: validar outlets/actions/celdas/segues y mostrar carga, vacío, error y éxito.
- Dependencias: Fases 1–4.
- Criterio de aceptación: sin conexiones rotas, pantallas mudas o dobles envíos.
- Pruebas: build y apertura manual de cada escena.

## F7.3 — Resolver shells y layout

- Estado: `EN PROGRESO`
- Archivos: `ControladoresStoryboard.swift`, ViewModels secundarios, storyboard, componentes/assets.
- Objetivo: implementar solo shells aprobados y garantizar layout en el iPhone de exposición.
- Dependencias: F3.4, F6.1 y F7.2.
- Criterio de aceptación: ninguna pantalla vacía accesible; sin restricciones rotas ni campos tapados.
- Pruebas: recorrido visible, Auto Layout, teclado, scroll y capturas.

---

## Estado real de FASE 7

COMPLETADO de forma verificable estáticamente: las escenas del MVP conservan
sus clases, módulos, IDs, outlets, acciones y relaciones; no se detectaron
destinos de segue rotos ni IDs de storyboard duplicados. Se revisaron Splash,
Onboarding, Login, ambas tab bars y los recorridos receptor/donante. Se
agregaron estados vacíos para Explorar, Mis solicitudes y Solicitudes recibidas,
se hicieron más legibles los estados de solicitudes y se bloqueó la interacción
durante aceptar/rechazar.

PENDIENTE DE VALIDACIÓN MANUAL EN MAC: comprobar el layout real, tamaños de
texto, teclado, scroll, contraste, funcionamiento visual de los botones,
transiciones, tab bars, estados vacíos y carga en Simulator. La ausencia de
`GoogleService-Info.plist` no afecta el arranque ni el modo MOCK.

`Main.storyboard` y `LaunchScreen.storyboard` no fueron modificados. Los dos
segues de onboarding que también están conectados a botones permanecen
bloqueados por `shouldPerformSegue`; la navegación efectiva sigue siendo la
del ViewModel/coordinador y requiere confirmación visual en Simulator.

# FASE 8 - Pruebas

## F8.1 — Automatizar reglas críticas

- Estado: `COMPLETADO`
- Archivos: `FoodLinkCore/Tests/FoodLinkCoreTests/**`.
- Objetivo: cubrir ruta inicial, solicitud, publicación y respuesta.
- Dependencias: Fases 1, 3 y 4.
- Criterio de aceptación: regresiones críticas reproducidas por tests.
- Pruebas: suite completa `swift test`.

## F8.2 — Guion receptor

- Estado: `PENDIENTE VALIDACIÓN MAC`
- Archivos: app y configuración elegida.
- Objetivo: validar Login → Explorar → Detalle → Solicitar → Mis solicitudes.
- Dependencias: Fases 1–3 y 7.
- Criterio de aceptación: recorrido completo tres veces consecutivas.
- Pruebas: instalación limpia, sesión restaurada, errores y navegación atrás.

## F8.3 — Guion donante

- Estado: `PENDIENTE VALIDACIÓN MAC`
- Archivos: app y configuración elegida.
- Objetivo: validar Login → Publicar → Recibidas → Aceptar/rechazar.
- Dependencias: Fases 1, 2, 4 y 7.
- Criterio de aceptación: recorrido completo tres veces consecutivas.
- Pruebas: publicación válida/inválida y ambos tipos de respuesta.

## F8.4 — Prueba cruzada y fallos

- Estado: `PENDIENTE VALIDACIÓN MAC`
- Archivos: estado mock compartido o backend, sesión y servicios.
- Objetivo: publicar → solicitar → responder → observar estado sin crashes.
- Dependencias: F8.2, F8.3 y F4.4.
- Criterio de aceptación: recorrido cruzado y fallos previsibles manejados.
- Pruebas: logout/login, listas vacías, sesión inválida, sin red y doble toque.

---

## Estado real de FASE 8

### COMPLETADO

- Se auditó estáticamente el arranque, onboarding, login, restauración,
  logout, rutas por rol, tabs, dependencias compartidas y conexiones del
  storyboard. No se detectaron regresiones estructurales.
- El modo oficial sigue siendo `MOCK`. `AppDependencies.mockState` conserva
  publicaciones y solicitudes durante la ejecución de la app, incluso al
  cerrar sesión. Logout limpia `SesionUsuario`, pero no reinicializa el estado
  mock. Al cerrar y volver a abrir la app, el estado mock se reconstruye desde
  `DatosMock`; no hay persistencia mock entre lanzamientos.
- La cobertura Core existente y revisada cubre login inválido, cantidades cero,
  negativas y mayores a la disponibilidad, publicación inválida, respuestas
  sobre solicitudes pendientes, rechazo con motivo, doble login y segunda
  resolución. Se añadieron pruebas para impedir doble publicación y doble
  solicitud.
- La lista vacía y la lista con datos alternan correctamente en Explorar,
  Mis solicitudes y Solicitudes recibidas; el contenido elimina el estado
  vacío antes de mostrarse.
- No se modificaron Firebase, `ios-ci.yml` ni `Main.storyboard`. La ausencia
  de `GoogleService-Info.plist` continúa siendo opcional y no bloquea el modo
  mock.

### PENDIENTE VALIDACIÓN MAC

- Ejecutar en Simulator el recorrido receptor y donante, incluyendo el flujo
  cruzado completo: publicar, logout, solicitar, logout, aceptar/rechazar y
  observar el estado actualizado.
- Comprobar visualmente teclado, scroll, Auto Layout, Safe Area, Tab Bar,
  alertas, loading, doble toque y estados vacíos.
- Confirmar el arranque con `GoogleService-Info.plist` en la configuración
  Firebase real y verificar eventos Analytics sin datos sensibles.

### BLOQUEADO

- Ningún punto de código o de tests está bloqueado. La validación visual
  requiere acceso a una Mac con Xcode y Simulator.

## Checklist manual en Mac

- [ ] PRUEBA A — Primera instalación: Splash, Onboarding y Login.
- [ ] PRUEBA B — Donante: Login, Inicio, Publicar y Solicitudes recibidas.
- [ ] PRUEBA C — Receptor: Login, Explorar, Detalle, Solicitar y Mis solicitudes.
- [ ] PRUEBA D — Flujo cruzado: donante publica, receptor solicita, donante
  acepta y receptor observa `Aceptada`.
- [ ] PRUEBA E — Rechazo: donante rechaza y receptor observa `Rechazada`.
- [ ] PRUEBA F — Persistencia: cerrar/reabrir y restaurar sesión.
- [ ] PRUEBA G — Logout: la sesión eliminada no se restaura.
- [ ] PRUEBA H — UI: teclado, scroll, Auto Layout, Safe Area, Tab Bar,
  alertas, loading y estados vacíos.
- [ ] PRUEBA I — Firebase: agregar el plist real, arrancar y verificar eventos
  Analytics.

---

# FASE 9 - Exposición

## F9.1 — Congelar modalidad y contingencia

- Estado: `COMPLETADO`
- Archivos: `AppConfig.swift`, mocks/configuración remota y `MVP_PLAN.md`.
- Objetivo: elegir datos reproducibles y mantener un build mock sin red.
- Dependencias: F8.4.
- Criterio de aceptación: modalidad oficial y contingencias documentadas.
- Pruebas: revisión estática; la ejecución en Simulator queda en la prueba final.

## F9.2 — Preparar guion y respaldo

- Estado: `COMPLETADO`
- Archivos: `MVP_PLAN.md`.
- Objetivo: disponer de guion, datos, credenciales y plan de contingencia.
- Dependencias: F9.1.
- Criterio de aceptación: pasos, accesos y plan alternativo documentados.
- Pruebas: el ensayo presencial y cualquier respaldo audiovisual quedan pendientes.

## F9.3 — Validación final

- Estado: `PENDIENTE VALIDACIÓN MAC`
- Archivos: alcance iOS, Simulator y documentación final.
- Objetivo: cerrar el MVP sin funciones secundarias de riesgo.
- Dependencias: F9.1 y F9.2.
- Criterio de aceptación: build exitoso, tests verdes, guiones repetibles, sin secretos ni dependencia de `admin-web`.
- Pruebas: `swift test`, build sin firma, instalación limpia y ejecución cruzada final.

---

## Estado final y alcance del MVP

La modalidad oficial de exposición es `MOCK`, sin dependencia de red ni del
backend remoto.

### Donante

- Iniciar sesión.
- Publicar un alimento.
- Consultar solicitudes recibidas.
- Aceptar o rechazar solicitudes.

### Receptor

- Iniciar sesión.
- Explorar alimentos disponibles.
- Ver el detalle de una publicación.
- Solicitar una donación.
- Consultar el estado de sus solicitudes.

### Capacidades transversales

- Onboarding, persistencia de sesión y logout.
- Navegación protegida por rol.
- Firebase Analytics opcional.
- Estados vacíos, validaciones, loading y protección contra doble interacción.

### Fuera del MVP

- Panel administrador móvil y aprobación administrativa móvil.
- Backend remoto como dependencia de la demostración.
- Chat, QR, confirmación física de entrega y tracking.
- Firebase Authentication.

## Credenciales mock de demostración

Estas credenciales son únicamente datos locales de demostración; no son
secretos reales ni realizan llamadas al backend.

| Rol | Correo | Contraseña |
|---|---|---|
| Receptor | `maria@foodlink.pe` | `Receptor123` |
| Donante | `juan@foodlink.pe` | `Donante123` |

## Guion oficial de exposición

### Ejecución REMOTE

Backend:

```text
SPRING_PROFILES_ACTIVE=local
DB_URL
DB_USERNAME
DB_PASSWORD
JWT_SECRET
APP_PUBLICACIONES_AUTO_APROBAR=true
```

iOS, argumento del Scheme en DEBUG:

```text
-FOODLINK_REMOTE
```

Flujo demo:

1. DONANTE: login → publicar.
2. RECEPTOR: login → explorar → solicitar.
3. DONANTE: solicitudes recibidas → aceptar/rechazar.
4. RECEPTOR: mis solicitudes → comprobar estado.

Firebase complementario:

- Firestore: `demo_publicaciones`, `demo_solicitudes`.
- Realtime Database: `demo_actividad`.

El `EstadoFoodLinkMock` conserva publicaciones y solicitudes entre logout y
login durante la misma ejecución. No se debe cerrar completamente la app
entre roles: al relanzarla, el estado mock se reinicializa desde `DatosMock`.

1. Abrir FoodLink y mostrar Splash.
2. Mostrar brevemente Onboarding si corresponde.
3. Iniciar sesión como donante.
4. Mostrar Inicio donante.
5. Publicar un alimento y mostrar la confirmación.
6. Cerrar sesión.
7. Iniciar sesión como receptor.
8. Abrir Explorar y localizar la publicación creada.
9. Abrir Detalle y solicitar una cantidad válida.
10. Mostrar la confirmación y abrir Mis solicitudes.
11. Verificar el estado `Pendiente`.
12. Cerrar sesión e iniciar sesión como donante.
13. Abrir Solicitudes recibidas y localizar la solicitud.
14. Aceptarla.
15. Cerrar sesión e iniciar sesión como receptor.
16. Abrir Mis solicitudes y mostrar el estado `Aceptada`.

### Recorrido alternativo de rechazo

Receptor solicita → donante rechaza con motivo → receptor abre Mis solicitudes
y observa el estado `Rechazada`.

## Datos recomendados para la demostración

### Publicación

- Título: `Frutas para donar`
- Descripción: `Frutas frescas disponibles para una organización de la zona.`
- Cantidad: `10`
- Unidad: `kg`
- Categoría: `Frutas`
- Dirección: `Ventanilla, Callao`

### Solicitud

- Cantidad: `5`
- Beneficiarios: `10`
- Notas: `Podemos recoger durante la tarde.`

Los valores respetan los campos y validaciones existentes del MVP.

## Checklist previo en Mac

### Mac / Xcode

- [ ] Ejecutar `git pull origin main`.
- [ ] Abrir `FoodLinkApp.xcodeproj`.
- [ ] Resolver los paquetes SPM.
- [ ] Seleccionar un simulador iPhone.
- [ ] Compilar y ejecutar sin errores rojos.
- [ ] Confirmar las tab bars correctas para ambos roles.

### Firebase

- [ ] Registrar `com.foodlink.app` en Firebase Console.
- [ ] Descargar `GoogleService-Info.plist`.
- [ ] Agregarlo al target `FoodLinkApp`.
- [ ] Confirmar la inicialización opcional mediante `FirebaseApp.configure()`.
- [ ] Validar al menos un evento Analytics.
- [ ] Confirmar que el flujo MOCK continúa si Firebase falla.

### Flujos

- [ ] Donante: login, publicar, confirmación, solicitudes recibidas,
  aceptar y rechazar.
- [ ] Receptor: login, explorar, detalle, solicitar y Mis solicitudes.
- [ ] Cruzado: publicación visible, solicitud visible, estado `Pendiente`,
  aceptar y estado `Aceptada`.

### UI

- [ ] Teclado y scroll.
- [ ] Auto Layout y Safe Area.
- [ ] Estados vacíos.
- [ ] Loading y alertas.
- [ ] Texto legible.

## Contingencias

- **Firebase no funciona:** continuar la demo; Analytics es opcional y no es
  dependencia del flujo principal.
- **No hay Internet:** usar MOCK; la demostración no depende del backend.
- **Se pierde el estado cruzado:** reiniciar la demostración desde el inicio,
  sin cerrar la app entre cambios de rol.
- **Onboarding no aparece:** puede estar marcado como completado en
  `UserDefaults`; no implica un fallo del flujo.
- **Existe una sesión guardada:** cerrar sesión antes de comenzar o limpiar
  los datos de la app para mostrar el recorrido desde cero.

## Explicación técnica breve

FoodLink usa UIKit y Storyboard para la interfaz. Los ViewControllers delegan
la presentación a ViewModels, que utilizan casos de uso y protocolos
`Repository`. `FoodLinkCore` contiene modelos, validaciones, reglas y casos de
uso independientes de UIKit. El MVP conecta esos protocolos con repositorios
Mock para una demostración estable; la arquitectura conserva repositorios
Remote para una futura integración. Firebase Analytics permanece aislado en
`FoodLinkApp` y no contamina `FoodLinkCore`.

## Backend como trabajo futuro

El backend remoto queda fuera de la demostración porque requiere una etapa de
integración específica para alinear DTO diferentes, `ApiResponse`, paginación,
refresh token, unidades identificadas por UUID, operaciones `PATCH` para
aceptar/rechazar y moderación de publicaciones. Esto mantiene el desacoplamiento
actual y no afecta la contingencia MOCK.

## Firebase en la exposición

La integración opcional registra los eventos:

- `login_foodlink`
- `publicacion_creada`
- `solicitud_creada`
- `solicitud_aceptada`
- `solicitud_rechazada`

Demuestra instrumentación analítica específica de la plataforma sin enviar
contraseñas, tokens, correos completos, direcciones exactas, coordenadas,
mensajes privados ni motivos de rechazo.

## PRUEBA FINAL EN MAC

Estado inicial de todos los puntos: `PENDIENTE`. Cambiar a `APROBADO` o
`FALLÓ` únicamente después de ejecutarlos realmente en Simulator.

| Punto interactivo | Estado | Evidencia / observación |
|---|---|---|
| A. Primera instalación: Splash, Onboarding y Login | PENDIENTE | — |
| B. Donante: login, Inicio, Publicar y Solicitudes recibidas | PENDIENTE | — |
| C. Receptor: login, Explorar, Detalle, Solicitar y Mis solicitudes | PENDIENTE | — |
| D. Flujo cruzado hasta `Aceptada` | PENDIENTE | — |
| E. Flujo de rechazo hasta `Rechazada` | PENDIENTE | — |
| F. Cerrar/reabrir y restaurar sesión | PENDIENTE | — |
| G. Logout no restaura la sesión eliminada | PENDIENTE | — |
| H. Teclado, scroll, layout, tabs, alertas, loading y vacíos | PENDIENTE | — |
| I. Firebase con plist real y eventos Analytics | PENDIENTE | — |

---

# Ruta crítica actual

1. F0.3 — resolver duplicados sin regenerar `Main.storyboard`.
2. F3.1 — desbloquear Solicitar donación.
3. F1.1–F1.3 — arranque, onboarding y sesión.
4. F2.1–F2.3 — dependencias y navegación por rol.
5. F3.2–F3.4 — completar receptor.
6. F4.1–F4.4 — completar donante y definir el final.
7. F7 — validar storyboard y presentación mínima.
8. F8 — probar los recorridos repetidamente.
9. F9 — congelar y preparar la exposición.
10. F5 y F6 se adelantan solo si backend o Firebase son requisitos obligatorios; de otro modo, van después del MVP mock estable.
