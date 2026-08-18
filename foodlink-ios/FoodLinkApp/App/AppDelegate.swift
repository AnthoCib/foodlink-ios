import UIKit
import FoodLinkCore

#if DEBUG
import FirebaseCore
#endif

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        AnalyticsFoodLink.configurar()
        #if DEBUG
        FirebaseSmokeTest.ejecutarUnaVezSiFueSolicitado()
        #endif
        return true
    }

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }
}

#if DEBUG
@MainActor
private enum FirebaseSmokeTest {
    private static let argumentoEjecucion = "-FIREBASE_SMOKE_TEST"
    private static let claveEjecucionCompleta = "firebase_smoke_test_v1_completado"
    private static var estaEnEjecucion = false

    static func ejecutarUnaVezSiFueSolicitado() {
        let argumentos = ProcessInfo.processInfo.arguments
        let flagDetectado = argumentos.contains(argumentoEjecucion)
        let yaEjecutado = UserDefaults.standard.bool(forKey: claveEjecucionCompleta)

        print("ARGUMENTOS APP:", argumentos)
        print("FIREBASE SMOKE FLAG DETECTADO:", flagDetectado)
        print("FIREBASE SMOKE YA EJECUTADO:", yaEjecutado)
        print("FIREBASE APP CONFIGURADA:", FirebaseApp.app() != nil)

        guard flagDetectado,
              !yaEjecutado,
              !estaEnEjecucion else {
            return
        }

        estaEnEjecucion = true
        Task {
            defer { estaEnEjecucion = false }

            do {
                let firestore = AppDependencies.firestoreFoodLink
                let realtime = AppDependencies.realtimeFoodLink

                guard firestore.estaDisponible else {
                    throw FirebaseFoodLinkError.noConfigurado
                }
                print("FIREBASE FIRESTORE DISPONIBLE")

                guard realtime.estaDisponible else {
                    throw FirebaseFoodLinkError.noConfigurado
                }
                print("FIREBASE REALTIME DISPONIBLE")

                let publicacion = DatosMock.publicaciones[0]
                try await firestore.guardarPublicacionDemo(publicacion)
                print("FIRESTORE PUBLICACION GUARDADA")

                let publicaciones = try await firestore.listarPublicacionesDemo()
                guard publicaciones.contains(where: { $0.id == publicacion.id }) else {
                    throw FirebaseSmokeTestError.publicacionNoRecuperada
                }
                print("FIRESTORE PUBLICACIONES LEIDAS: \(publicaciones.count)")

                let solicitud = DatosMock.solicitudes[0]
                try await firestore.guardarSolicitudDemo(solicitud)
                print("FIRESTORE SOLICITUD GUARDADA")

                let solicitudes = try await firestore.listarSolicitudesDemo()
                guard solicitudes.contains(where: { $0.id == solicitud.id }) else {
                    throw FirebaseSmokeTestError.solicitudNoRecuperada
                }
                print("FIRESTORE SOLICITUDES LEIDAS: \(solicitudes.count)")

                try await firestore.actualizarEstadoSolicitudDemo(
                    id: solicitud.id,
                    estado: .aceptada,
                    motivo: nil
                )
                print("FIRESTORE SOLICITUD ACTUALIZADA: ACEPTADA")

                try await realtime.registrarActividad(
                    usuarioId: "receptor123",
                    rol: "RECEPTOR",
                    ultimaAccion: "firebase_smoke_test",
                    online: true
                )
                print("REALTIME ACTIVIDAD GUARDADA")

                UserDefaults.standard.set(true, forKey: claveEjecucionCompleta)
                print("FIREBASE SMOKE TEST COMPLETADO")
            } catch {
                print("FIREBASE SMOKE TEST ERROR: \(error.localizedDescription)")
            }
        }
    }
}

private enum FirebaseSmokeTestError: LocalizedError {
    case publicacionNoRecuperada
    case solicitudNoRecuperada

    var errorDescription: String? {
        switch self {
        case .publicacionNoRecuperada:
            return "Firestore no devolvió la publicación guardada."
        case .solicitudNoRecuperada:
            return "Firestore no devolvió la solicitud guardada."
        }
    }
}
#endif
