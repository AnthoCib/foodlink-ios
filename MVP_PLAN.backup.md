# Plan vivo de ejecución — MVP FoodLink iOS

## Objetivo del MVP

Entregar una aplicación iOS demostrable de extremo a extremo para dos roles:

- Receptor: iniciar sesión, explorar una publicación, ver su detalle, solicitar una donación y consultar la solicitud creada.
- Donante: iniciar sesión, publicar un alimento, consultar solicitudes recibidas y aceptar o rechazar una solicitud.

La prioridad es una demostración estable y repetible. Las áreas de implementación son `foodlink-ios/FoodLinkApp` y `foodlink-ios/FoodLinkCore`. `foodlink-backend` es referencia o integración controlada; no se modifica como parte de este plan. `admin-web` queda fuera de alcance.

## Estados

- `PENDIENTE`: trabajo aún no iniciado.
- `EN PROGRESO`: trabajo iniciado y todavía no aceptado.
- `COMPLETADO`: criterio de aceptación verificado con evidencia.

Actualizar el estado de cada tarea al avanzar. Una fase puede comenzar parcialmente cuando sus dependencias concretas estén completadas, pero no debe darse por cerrada hasta cumplir todos sus criterios obligatorios.

## Decisiones de alcance

- La primera versión demostrable usará repositorios mock compartidos y persistencia local real.
- La integración con backend se habilitará solo después de estabilizar los dos flujos mock.
- Filtros, mapa, notificaciones, perfil, imágenes y entrega final son secundarios salvo que sean requisito explícito de la exposición.
- No ejecutar `xcodegen generate` mientras existan fuentes duplicadas o ambiguas.
- No renombrar outlets, actions, Storyboard IDs ni Segue IDs sin documentar la migración.

---

# FASE 0 - Compilación y estabilidad

## F0-T1 — Verificar compilación de FoodLinkCore

- Estado: `COMPLETADO`
- Archivos involucrados: `foodlink-ios/FoodLinkCore/Package.swift`, `foodlink-ios/FoodLinkCore/Sources/**`, `foodlink-ios/FoodLinkCore/Tests/**`
- Objetivo: confirmar que el paquete Core compila y su suite actual es estable.
- Criterio de aceptación: `swift test` termina con código 0 y todos los tests pasan.
- Dependencias: Xcode completo seleccionado o `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`.
- Pruebas necesarias: ejecutar `swift test`; evidencia actual: 7 tests ejecutados, 0 fallos.

## F0-T2 — Verificar compilación de FoodLinkApp

- Estado: `COMPLETADO`
- Archivos involucrados: `foodlink-ios/FoodLinkApp/FoodLinkApp.xcodeproj`, `foodlink-ios/FoodLinkApp/App/**`, `foodlink-ios/FoodLinkCore/**`
- Objetivo: confirmar que la aplicación y el storyboard compilan para simulador sin firma.
- Criterio de aceptación: `xcodebuild` termina con `BUILD SUCCEEDED` usando iOS Simulator y `CODE_SIGNING_ALLOWED=NO`.
- Dependencias: Xcode completo y resolución local de FoodLinkCore.
- Pruebas necesarias: ejecutar el comando de build documentado en `AGENTS.md`; evidencia actual: build exitoso.

## F0-T3 — Normalizar la selección local de herramientas

- Estado: `PENDIENTE`
- Archivos involucrados: documentación de desarrollo que se decida actualizar; no requiere cambios de producto.
- Objetivo: evitar que `swift test` y `xcodebuild` usen únicamente Command Line Tools.
- Criterio de aceptación: ambos comandos funcionan desde una terminal nueva sin ajustes improvisados, o el comando con `DEVELOPER_DIR` queda documentado.
- Dependencias: instalación local de Xcode.
- Pruebas necesarias: `xcode-select -p`, `swift --version`, `xcodebuild -version`, build y tests desde terminal nueva.

## F0-T4 — Resolver fuentes duplicadas y membresía del target

- Estado: `PENDIENTE`
- Archivos involucrados: `foodlink-ios/FoodLinkApp/App/Controladores/IncioDonanteViewController.swift`, `InicioDonanteViewController.swift`, `InicioDonanteViewontroller.swift`, `Controladores/.swift`, `foodlink-ios/FoodLinkCore/Sources/FoodLinkCore/Aplicacion/CasosUso/.swift`, las dos versiones de `AlmacenPreferenciasUserDefaults.swift`, `FoodLinkApp.xcodeproj/project.pbxproj`, `project.yml`.
- Objetivo: conservar una única implementación válida por tipo y hacer coherentes el proyecto Xcode y `project.yml`.
- Criterio de aceptación: no existen declaraciones duplicadas; la membresía del target es explícita; regenerar con XcodeGen, si se decide hacerlo, no provoca redeclaraciones ni altera fuentes inesperadamente.
- Dependencias: F0-T1 y F0-T2 como línea base.
- Pruebas necesarias: búsqueda de nombres duplicados con `rg`, build de app, `swift test` y revisión del diff de proyecto si se usa XcodeGen.

## F0-T5 — Establecer una verificación rápida antes de cada entrega

- Estado: `PENDIENTE`
- Archivos involucrados: documentación o script de validación dentro de `foodlink-ios`, si se aprueba crear uno.
- Objetivo: disponer de una secuencia reproducible de compilación y tests.
- Criterio de aceptación: una sola secuencia documentada valida FoodLinkCore y FoodLinkApp sin firma.
- Dependencias: F0-T3 y F0-T4.
- Pruebas necesarias: ejecutar la secuencia completa dos veces desde un estado limpio de procesos.

---

# FASE 1 - Login y sesión

## F1-T1 — Conectar SplashViewController con SplashViewModel

- Estado: `PENDIENTE`
- Archivos involucrados: `SplashViewController.swift`, `SplashOnboardingViewModels.swift`, `AutenticacionCasosUso.swift`, `AppDependencies.swift`, `StoryboardRouter.swift`.
- Objetivo: resolver la ruta inicial según onboarding y sesión persistida, en lugar de navegar siempre al onboarding.
- Criterio de aceptación: el splash dirige a onboarding, login, inicio receptor o inicio donante según el estado real; no usa un retraso fijo como única decisión.
- Dependencias: F0-T4.
- Pruebas necesarias: pruebas Core de las cuatro rutas y pruebas manuales con preferencias/sesión vacías y pobladas.

## F1-T2 — Completar onboarding mínimo

- Estado: `PENDIENTE`
- Archivos involucrados: `OnboardingViewController.swift`, `SplashOnboardingViewModels.swift`, `AlmacenPreferenciasUserDefaults.swift`, `Main.storyboard`.
- Objetivo: permitir continuar u omitir, persistir la finalización y navegar una sola vez a login.
- Criterio de aceptación: completar u omitir guarda `onboardingCompletado`; al reiniciar no vuelve a aparecer salvo que se restablezcan datos.
- Dependencias: F1-T1 y autorización para modificar storyboard cuando comience esta tarea.
- Pruebas necesarias: primera instalación, continuar, omitir, relanzar app y borrar datos del simulador.

## F1-T3 — Consolidar login mock demostrable

- Estado: `PENDIENTE`
- Archivos involucrados: `InicioSesionViewController.swift`, `InicioSesionViewModel.swift`, `AutenticacionCasosUso.swift`, `RepositorioAutenticacionMock.swift`, `Validador.swift`.
- Objetivo: definir credenciales o reglas de acceso claras para entrar como receptor y donante durante la exposición.
- Criterio de aceptación: hay dos accesos documentados y reproducibles; validaciones y errores se muestran; un login correcto guarda sesión y navega una sola vez.
- Dependencias: F1-T1.
- Pruebas necesarias: campos vacíos, contraseña inválida, login receptor, login donante y doble toque durante carga.

## F1-T4 — Validar persistencia y cierre de sesión

- Estado: `PENDIENTE`
- Archivos involucrados: `AlmacenSesionCoreData.swift`, `AlmacenSesionKeychain.swift`, `UIViewController+FoodLink.swift`, `AutenticacionCasosUso.swift`, `AppDependencies.swift`.
- Objetivo: conservar una sesión válida entre lanzamientos y limpiarla por completo al cerrar sesión.
- Criterio de aceptación: relanzar mantiene el rol; cerrar sesión vuelve a login; un segundo relanzamiento no restaura la sesión cerrada.
- Dependencias: F1-T1 y F1-T3.
- Pruebas necesarias: guardar/leer/limpiar sesión, relanzamiento, cierre de sesión receptor y donante, persistencia corrupta controlada.

---

# FASE 2 - Navegación por rol

## F2-T1 — Centralizar IDs y cambios de raíz

- Estado: `PENDIENTE`
- Archivos involucrados: `StoryboardContract.swift`, `StoryboardRouter.swift`, `InicioSesionViewController.swift`, `SplashViewController.swift`.
- Objetivo: eliminar IDs de storyboard dispersos y usar un único router para cambios de raíz.
- Criterio de aceptación: login y splash usan `StoryboardID`; no quedan literales duplicados para `receptorTabBar` o `donanteTabBar`.
- Dependencias: F1-T1 y F1-T3.
- Pruebas necesarias: búsqueda estática de IDs, login por ambos roles y restauración de sesión.

## F2-T2 — Verificar composición de tabs por rol

- Estado: `PENDIENTE`
- Archivos involucrados: `Main.storyboard`, controladores de inicio, `StoryboardContract.swift`.
- Objetivo: garantizar que receptor y donante solo vean sus tres pestañas MVP y que los accesos rápidos seleccionen la pestaña correcta.
- Criterio de aceptación: receptor ve Inicio/Explorar/Solicitudes; donante ve Inicio/Publicar/Solicitudes; los botones de inicio abren el índice correcto.
- Dependencias: F2-T1.
- Pruebas necesarias: navegación manual completa por ambas tab bars y verificación en un iPhone Simulator.

## F2-T3 — Proteger rutas incompatibles con el rol

- Estado: `PENDIENTE`
- Archivos involucrados: `StoryboardRouter.swift`, controladores raíz, sesión y modelos de rol.
- Objetivo: evitar que una sesión donante abra accidentalmente la raíz receptora y viceversa.
- Criterio de aceptación: la raíz se deriva siempre de la sesión; administrador recibe una salida controlada y no entra a una tab bar móvil.
- Dependencias: F2-T1 y F1-T4.
- Pruebas necesarias: sesiones receptor, donante, administrador y sesión ausente/corrupta.

---

# FASE 3 - Flujo Receptor

## F3-T1 — Reparar envío de Solicitar donación

- Estado: `PENDIENTE`
- Archivos involucrados: `SolicitarDonacionViewController.swift`, `SolicitudesViewModels.swift`, `SolicitudesCasosUso.swift`, `Validador.swift`.
- Objetivo: copiar cantidad, beneficiarios, fecha y notas del formulario al ViewModel antes de enviar.
- Criterio de aceptación: una solicitud válida se crea; aparece la confirmación y se muestra posteriormente en Mis solicitudes; los valores inválidos muestran errores útiles.
- Dependencias: F0-T4.
- Pruebas necesarias: cantidad vacía, cero, mayor al disponible y válida; beneficiarios inválidos; fecha pasada/futura; notas vacías y máximas.

## F3-T2 — Validar Explorar → Detalle → Solicitar

- Estado: `PENDIENTE`
- Archivos involucrados: `ExplorarViewController.swift`, `DetalleAlimentoViewController.swift`, `SolicitarDonacionViewController.swift`, `Main.storyboard`, `StoryboardContract.swift`.
- Objetivo: asegurar transferencia correcta de publicación e ID entre las tres pantallas.
- Criterio de aceptación: seleccionar cualquier alimento abre su detalle correcto y el formulario conserva publicación, disponibilidad y unidad.
- Dependencias: F3-T1.
- Pruebas necesarias: lista con varios alimentos, selección de cada fila, navegación atrás, reapertura y ausencia controlada de publicación.

## F3-T3 — Completar Mis solicitudes para el guion MVP

- Estado: `PENDIENTE`
- Archivos involucrados: `MisSolicitudesViewController.swift`, `SolicitudesViewModels.swift`, `RepositorioSolicitudesMock.swift`, `Main.storyboard`.
- Objetivo: mostrar inmediatamente la solicitud creada y filtrar correctamente activas, completadas y canceladas.
- Criterio de aceptación: después de solicitar, la nueva entrada aparece en Activas con cantidad y estado correctos; los segmentos no mezclan estados.
- Dependencias: F3-T1 y estado mock compartido.
- Pruebas necesarias: lista vacía, una y varias solicitudes; cambio entre segmentos; retorno desde formulario.

## F3-T4 — Estabilizar Inicio receptor

- Estado: `PENDIENTE`
- Archivos involucrados: `InicioReceptorViewController.swift`, `InicioViewModels.swift`, `RepositorioPublicacionesMock.swift`, `RepositorioSolicitudesMock.swift`.
- Objetivo: presentar saludo, alimentos disponibles y solicitudes activas consistentes con el estado compartido.
- Criterio de aceptación: las métricas se actualizan al volver a Inicio y los botones abren Explorar y Solicitudes.
- Dependencias: F3-T3 y F2-T2.
- Pruebas necesarias: antes y después de crear solicitud, cambio de tab y relanzamiento según el alcance mock acordado.

## F3-T5 — Definir alcance de filtros y mapa

- Estado: `PENDIENTE`
- Archivos involucrados: `ControladoresStoryboard.swift`, `ExplorarFiltrosViewModels.swift`, `DetalleMapaViewModels.swift`, `Main.storyboard`, guías de pantallas.
- Objetivo: decidir si filtros y mapa son necesarios para la exposición o se difieren formalmente.
- Criterio de aceptación: decisión documentada; si se incluyen, existe navegación y una interacción mínima funcional; si se difieren, el flujo principal no muestra controles muertos.
- Dependencias: F3-T2 y requisitos definitivos de exposición.
- Pruebas necesarias: según decisión, búsqueda/filtros/radio o verificación de ausencia de accesos incompletos.

---

# FASE 4 - Flujo Donante

## F4-T1 — Estabilizar Publicar alimento en modo mock

- Estado: `PENDIENTE`
- Archivos involucrados: `PublicarAlimentoViewController.swift`, `PublicarAlimentoViewModel.swift`, `PublicacionesCasosUso.swift`, `RepositorioPublicacionesMock.swift`.
- Objetivo: crear publicaciones válidas que permanezcan disponibles durante la demo y aparezcan en Explorar.
- Criterio de aceptación: el formulario valida, publica, confirma, limpia campos y actualiza el estado mock compartido sin duplicados inesperados.
- Dependencias: F0-T4 y F2-T2.
- Pruebas necesarias: límites de título/descripción/cantidad/dirección/fechas; publicación válida; regreso al inicio; visibilidad desde receptor.

## F4-T2 — Alinear categorías y unidades mock

- Estado: `PENDIENTE`
- Archivos involucrados: `PublicarAlimentoViewController.swift`, `DatosMock.swift`, `RepositorioPublicacionesMock.swift`, modelos de publicación.
- Objetivo: usar un catálogo coherente y evitar UUID/textos que no correspondan al estado mock.
- Criterio de aceptación: toda opción del picker crea una publicación con categoría y unidad correctas y luego puede listarse/abrirse.
- Dependencias: F4-T1.
- Pruebas necesarias: publicar al menos un elemento por categoría representativa y por unidad usada en el guion.

## F4-T3 — Completar Solicitudes recibidas

- Estado: `PENDIENTE`
- Archivos involucrados: `SolicitudesRecibidasViewController.swift`, `SolicitudesViewModels.swift`, `RepositorioSolicitudesMock.swift`, `Main.storyboard`.
- Objetivo: mostrar solicitudes del receptor y permitir aceptar o rechazar con actualización inmediata.
- Criterio de aceptación: aceptar cambia el estado y retira la entrada de pendientes; rechazar guarda el resultado y respeta el motivo; ninguna acción se ofrece sobre solicitudes resueltas.
- Dependencias: F3-T1 y estado mock compartido.
- Pruebas necesarias: aceptar, rechazar con/sin motivo, repetir acción, filtros pendiente/resueltas y lista vacía.

## F4-T4 — Estabilizar Inicio donante

- Estado: `PENDIENTE`
- Archivos involucrados: `IncioDonanteViewController.swift` o su nombre final, `InicioViewModels.swift`, repositorios mock.
- Objetivo: reflejar publicaciones y solicitudes pendientes y ofrecer accesos rápidos correctos.
- Criterio de aceptación: métricas actualizadas al volver a Inicio; botones abren Publicar y Solicitudes recibidas.
- Dependencias: F4-T1, F4-T3 y F0-T4.
- Pruebas necesarias: antes/después de publicar, recibir y responder una solicitud.

## F4-T5 — Definir punto final de la donación para el MVP

- Estado: `PENDIENTE`
- Archivos involucrados: documentación del MVP; potencialmente modelos/casos de uso de reserva y entrega si se incluyen.
- Objetivo: decidir si “solicitud aceptada” es el final demostrable o si se requiere confirmación de entrega.
- Criterio de aceptación: alcance aprobado y guion coherente; si se exige entrega, existen tareas adicionales antes de cerrar esta fase.
- Dependencias: requisitos académicos y F4-T3.
- Pruebas necesarias: recorrido completo hasta el punto final acordado.

---

# FASE 5 - Persistencia y backend

## F5-T1 — Congelar y documentar el contrato iOS/backend

- Estado: `PENDIENTE`
- Archivos involucrados: `foodlink-ios/DOCUMENTACION_ENDPOINTS.md`, `RutasAPI.swift`, DTO/modelos iOS; controladores y DTO backend como referencia de solo lectura.
- Objetivo: registrar rutas, métodos, parámetros, paginación, bodies y responses reales.
- Criterio de aceptación: existe una matriz contractual sin contradicciones entre documentación, iOS y backend.
- Dependencias: flujos mock F3 y F4 estables.
- Pruebas necesarias: contrastar cada operación MVP con controladores/DTO backend y ejemplos HTTP/Swagger.

## F5-T2 — Adaptar autenticación remota

- Estado: `PENDIENTE`
- Archivos involucrados: `RepositoriosRemotos.swift`, DTO de login/logout, `Usuario.swift`, `ClienteHTTP.swift`, `AlmacenSesionCoreData.swift` o Keychain.
- Objetivo: decodificar `LoginResponse`/`UsuarioResponse`, mapear roles y enviar refresh token al logout.
- Criterio de aceptación: login real receptor/donante funciona; token se adjunta; logout real responde sin error de decodificación.
- Dependencias: F5-T1 y backend disponible.
- Pruebas necesarias: tests con respuestas JSON reales, 401, roles múltiples, logout y sesión expirada.

## F5-T3 — Adaptar publicaciones y catálogos remotos

- Estado: `PENDIENTE`
- Archivos involucrados: `RutasAPI.swift`, `RepositoriosRemotos.swift`, DTO de publicaciones, modelos y mappers nuevos, `PublicarAlimentoViewController.swift`.
- Objetivo: soportar `/api/v1/categorias`, unidades de medida, páginas, publicación y detalle del backend.
- Criterio de aceptación: listar, abrir detalle y publicar contra backend sin errores de ruta o decodificación.
- Dependencias: F5-T1 y F5-T2.
- Pruebas necesarias: fixture JSON, página vacía/con contenido, catálogo, crear publicación y volver a consultarla.

## F5-T4 — Adaptar solicitudes remotas

- Estado: `PENDIENTE`
- Archivos involucrados: `RepositoriosRemotos.swift`, `SolicitudesDTO.swift`, `Solicitud.swift`, `RutasAPI.swift`.
- Objetivo: usar `cantidadSolicitada`, respuestas paginadas y `PATCH` para aceptar/rechazar.
- Criterio de aceptación: receptor crea/lista y donante lista/responde solicitudes reales.
- Dependencias: F5-T2 y F5-T3.
- Pruebas necesarias: fixtures, crear, listar mías/recibidas, aceptar, rechazar y conflictos de disponibilidad.

## F5-T5 — Resolver inicio por rol en modo remoto

- Estado: `PENDIENTE`
- Archivos involucrados: casos de uso de inicio, repositorios remotos, modelos `InicioReceptor`/`InicioDonante`.
- Objetivo: eliminar dependencia de endpoints `/inicio/receptor` y `/inicio/donante` inexistentes, componiendo los datos desde endpoints reales o acordando un contrato backend futuro.
- Criterio de aceptación: ambos inicios cargan datos reales sin endpoints inexistentes.
- Dependencias: F5-T3 y F5-T4.
- Pruebas necesarias: usuario nuevo, usuario con actividad, errores parciales y sesión expirada.

## F5-T6 — Configurar conectividad local segura

- Estado: `PENDIENTE`
- Archivos involucrados: `AppConfig.swift`, `Info.plist`, configuración de esquema no sensible y documentación.
- Objetivo: configurar `FOODLINK_API_BASE_URL` y las reglas mínimas de red para simulador/dispositivo sin credenciales en el repositorio.
- Criterio de aceptación: URL configurable por entorno; no hay secretos; backend local responde desde el destino de prueba previsto.
- Dependencias: F5-T2 y entorno de backend.
- Pruebas necesarias: misma Mac, IP LAN si se usa dispositivo, servidor inaccesible y URL inválida.

## F5-T7 — Elegir almacenamiento definitivo de tokens

- Estado: `PENDIENTE`
- Archivos involucrados: `AlmacenSesionCoreData.swift`, `AlmacenSesionKeychain.swift`, `AppDependencies.swift`.
- Objetivo: almacenar tokens en Keychain y conservar solo datos no sensibles donde corresponda.
- Criterio de aceptación: tokens no quedan en Core Data; sesión se restaura y elimina correctamente.
- Dependencias: F5-T2.
- Pruebas necesarias: guardar, actualizar, leer y eliminar; reinstalación/restablecimiento según comportamiento esperado.

---

# FASE 6 - Firebase mínimo requerido

## F6-T1 — Confirmar el requisito Firebase de la exposición

- Estado: `PENDIENTE`
- Archivos involucrados: documentación del proyecto y requisitos académicos.
- Objetivo: definir si Firebase se exige para notificaciones push, analítica, crash reporting o autenticación, evitando integrar productos innecesarios.
- Criterio de aceptación: producto Firebase, evento demostrable y entornos quedan documentados; si no es obligatorio, la fase se cierra como diferida con aprobación explícita.
- Dependencias: requisitos académicos definitivos.
- Pruebas necesarias: revisión del rubric o confirmación del responsable académico.

## F6-T2 — Integrar únicamente Firebase Core

- Estado: `PENDIENTE`
- Archivos involucrados: `FoodLinkApp.xcodeproj` o `project.yml`, `AppDelegate.swift`, configuración Firebase por entorno, `.gitignore` si aplica.
- Objetivo: inicializar Firebase con la mínima dependencia requerida y sin credenciales privadas.
- Criterio de aceptación: app inicia con y sin configuración de desarrollo controlada; no se incluyen llaves de servidor ni archivos secretos.
- Dependencias: F6-T1 y F0-T4.
- Pruebas necesarias: build, arranque limpio y revisión de logs de inicialización.

## F6-T3 — Implementar capacidad Firebase mínima acordada

- Estado: `PENDIENTE`
- Archivos involucrados: dependerán de F6-T1; previsiblemente `AppDelegate.swift`, servicios iOS y `Info.plist`/entitlements para FCM.
- Objetivo: implementar una sola capacidad demostrable, preferentemente registro de token y recepción de notificación si push es obligatorio.
- Criterio de aceptación: la capacidad acordada funciona en el dispositivo/destino compatible y falla de forma controlada cuando no está disponible.
- Dependencias: F6-T2; para push, cuenta Apple, APNs, dispositivo físico o entorno compatible y backend/proveedor de envío.
- Pruebas necesarias: permiso denegado/aceptado, token, foreground/background y recepción real según alcance.

---

# FASE 7 - Storyboard y conexiones pendientes

## F7-T1 — Auditar nuevamente IDs, outlets, actions y celdas después de cambios

- Estado: `PENDIENTE`
- Archivos involucrados: `Main.storyboard`, `StoryboardContract.swift`, todos los ViewControllers incluidos en el target.
- Objetivo: mantener sincronizado el contrato de storyboard con el código.
- Criterio de aceptación: no hay conexiones rotas, IDs duplicados ni segues requeridos sin identificador; storyboard compila.
- Dependencias: Fases 1–4 implementadas.
- Pruebas necesarias: `ibtool` vía build, inspección de conexiones y apertura de cada escena.

## F7-T2 — Completar estados visuales indispensables

- Estado: `PENDIENTE`
- Archivos involucrados: controladores de listas/formularios y `Main.storyboard`.
- Objetivo: mostrar carga, vacío, error, éxito y controles deshabilitados en las pantallas del guion.
- Criterio de aceptación: ninguna pantalla principal queda en blanco sin explicación ni permite envíos duplicados durante carga.
- Dependencias: F3 y F4.
- Pruebas necesarias: datos vacíos, carga, error forzado, éxito y doble toque.

## F7-T3 — Resolver pantallas secundarias pendientes

- Estado: `PENDIENTE`
- Archivos involucrados: `ControladoresStoryboard.swift`, ViewModels de filtros, mapa, notificaciones y perfil, `Main.storyboard`.
- Objetivo: implementar solo las pantallas secundarias aprobadas o retirar accesos incompletos del recorrido demostrable.
- Criterio de aceptación: no existen botones visibles que lleven a shells vacíos; cada pantalla incluida tiene navegación de entrada/salida.
- Dependencias: F3-T5, F6-T1 y alcance de exposición.
- Pruebas necesarias: recorrido manual de cada pantalla incluida y build para simulador.

## F7-T4 — Revisar layout en dispositivo de exposición

- Estado: `PENDIENTE`
- Archivos involucrados: `Main.storyboard`, componentes UIKit y assets.
- Objetivo: evitar textos cortados, campos inaccesibles por teclado y restricciones ambiguas.
- Criterio de aceptación: todas las pantallas MVP son utilizables en el modelo de iPhone elegido, orientación vertical y tamaños de texto estándar.
- Dependencias: F7-T1 y F7-T2.
- Pruebas necesarias: warnings de Auto Layout, teclado, scroll de formularios y capturas de cada pantalla.

---

# FASE 8 - Pruebas de demostración

## F8-T1 — Automatizar pruebas críticas de FoodLinkCore

- Estado: `PENDIENTE`
- Archivos involucrados: `FoodLinkCore/Tests/FoodLinkCoreTests/**`.
- Objetivo: cubrir creación de solicitud, publicación, respuesta, rutas iniciales y estado compartido.
- Criterio de aceptación: tests reproducen las reglas críticas y fallan ante las regresiones conocidas de la auditoría.
- Dependencias: Fases 1, 3 y 4.
- Pruebas necesarias: suite completa `swift test`, incluidos casos válidos y límites.

## F8-T2 — Ejecutar guion receptor en simulador

- Estado: `PENDIENTE`
- Archivos involucrados: app compilada y datos mock/entorno remoto elegido.
- Objetivo: validar el recorrido receptor sin intervención técnica.
- Criterio de aceptación: Splash/Login → Inicio → Explorar → Detalle → Solicitar → Mis solicitudes termina correctamente tres veces consecutivas.
- Dependencias: Fases 1–3 y F7.
- Pruebas necesarias: instalación limpia, sesión existente, errores de formulario, navegación atrás y repetición completa.

## F8-T3 — Ejecutar guion donante en simulador

- Estado: `PENDIENTE`
- Archivos involucrados: app compilada y datos mock/entorno remoto elegido.
- Objetivo: validar publicación y respuesta a solicitudes sin intervención técnica.
- Criterio de aceptación: Login donante → Publicar → Solicitudes recibidas → Aceptar/rechazar termina correctamente tres veces consecutivas.
- Dependencias: Fases 1, 2 y 4 y F7.
- Pruebas necesarias: publicación válida/inválida, solicitud pendiente, aceptar, rechazar y listas actualizadas.

## F8-T4 — Ejecutar prueba cruzada receptor/donante

- Estado: `PENDIENTE`
- Archivos involucrados: estado mock compartido o backend de prueba, sesión y ambos flujos.
- Objetivo: demostrar que una acción de un rol aparece correctamente para el otro.
- Criterio de aceptación: donante publica; receptor ve y solicita; donante recibe y responde; receptor observa el nuevo estado, dentro del alcance de persistencia elegido.
- Dependencias: F8-T2, F8-T3 y F4-T5.
- Pruebas necesarias: recorrido cruzado completo, logout/login entre roles y reinicio donde corresponda.

## F8-T5 — Pruebas de fallos previsibles

- Estado: `PENDIENTE`
- Archivos involucrados: app completa, configuración y servicios.
- Objetivo: evitar bloqueos durante la exposición por datos o entorno adversos.
- Criterio de aceptación: la app no se cierra ante campos vacíos, red ausente, sesión inválida, listas vacías ni navegación repetida.
- Dependencias: todas las fases funcionales aplicables.
- Pruebas necesarias: modo avión si se usa backend, backend detenido, token inválido, datos vacíos, doble toque y relanzamiento.

---

# FASE 9 - Preparación para exposición

## F9-T1 — Congelar modalidad y datos de demo

- Estado: `PENDIENTE`
- Archivos involucrados: `AppConfig.swift`, datos mock o configuración del entorno remoto, documentación del guion.
- Objetivo: elegir exactamente mock o remoto y congelar datos reproducibles.
- Criterio de aceptación: no hay cambios manuales de último minuto; credenciales/usuarios, publicaciones iniciales y resultado esperado están documentados.
- Dependencias: F8-T4.
- Pruebas necesarias: instalación limpia y ejecución del guion con la configuración congelada.

## F9-T2 — Preparar guion de exposición

- Estado: `PENDIENTE`
- Archivos involucrados: documento de exposición por crear; no requiere cambios de producto.
- Objetivo: presentar problema, roles y recorrido completo en pocos minutos.
- Criterio de aceptación: guion incluye pasos, textos a explicar, duración, credenciales de demo y plan alternativo.
- Dependencias: F9-T1.
- Pruebas necesarias: ensayo cronometrado al menos tres veces.

## F9-T3 — Preparar contingencia sin red

- Estado: `PENDIENTE`
- Archivos involucrados: `AppConfig.swift`, mocks y documento de exposición.
- Objetivo: garantizar una demostración disponible si Firebase o backend fallan.
- Criterio de aceptación: existe un build mock verificado que reproduce los flujos centrales sin red y sin recompilación durante la exposición.
- Dependencias: F3, F4 y F9-T1.
- Pruebas necesarias: modo avión y ejecución de ambos guiones.

## F9-T4 — Generar evidencia visual y técnica

- Estado: `PENDIENTE`
- Archivos involucrados: capturas/grabación y reporte de validación por crear.
- Objetivo: disponer de respaldo si el simulador o proyector falla.
- Criterio de aceptación: hay capturas o video corto de ambos flujos y registro final de build/tests.
- Dependencias: F8-T2 y F8-T3.
- Pruebas necesarias: reproducir el video, verificar legibilidad y repetir build/tests finales.

## F9-T5 — Checklist final de entrega

- Estado: `PENDIENTE`
- Archivos involucrados: todo el alcance iOS y documentación final.
- Objetivo: cerrar el MVP sin incorporar cambios secundarios de riesgo.
- Criterio de aceptación: build exitoso, tests verdes, guiones aprobados, configuración congelada, ningún secreto versionado y ninguna dependencia de `admin-web`.
- Dependencias: F9-T1 a F9-T4.
- Pruebas necesarias: build final sin firma, `swift test`, instalación limpia y una última ejecución receptor/donante.

---

# Ruta crítica recomendada

1. F0-T3 y F0-T4.
2. F1-T1 a F1-T4.
3. F2-T1 y F2-T2.
4. F3-T1 a F3-T4.
5. F4-T1 a F4-T5.
6. F7-T1, F7-T2 y F7-T4.
7. F8-T1 a F8-T5.
8. F9 completa.
9. F5 y F6 solo cuando el MVP mock sea estable o el requisito académico las haga obligatorias.

# Definición de MVP funcional

El MVP se considera funcional cuando:

- FoodLinkCore y FoodLinkApp compilan de forma reproducible.
- Login, restauración de sesión y logout funcionan para receptor y donante.
- El receptor puede explorar, ver detalle, crear una solicitud y verla en su lista.
- El donante puede publicar, recibir la solicitud y aceptarla o rechazarla.
- El cambio de estado puede demostrarse entre ambos roles.
- Los dos guiones se completan tres veces consecutivas sin crash ni ajustes de código.
- Existe un modo mock sin red listo como contingencia.
- No hay secretos, dependencias de `admin-web` ni pantallas incompletas dentro del recorrido presentado.
