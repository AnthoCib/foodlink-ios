import Foundation

#if canImport(FirebaseAnalytics)
import FirebaseAnalytics
#endif

#if canImport(FirebaseCore)
import FirebaseCore
#endif

enum AnalyticsFoodLink {
    private static var configurado = false

    static func configurar() {
        #if canImport(FirebaseCore)
        guard Bundle.main.url(forResource: "GoogleService-Info", withExtension: "plist") != nil else {
            return
        }

        guard FirebaseApp.app() == nil else {
            configurado = true
            return
        }

        FirebaseApp.configure()
        configurado = true
        #endif
    }

    static func registrarLogin(rol: String) {
        registrar(nombre: "login_foodlink", parametros: ["rol": rol])
    }

    static func registrarPublicacionCreada(categoria: String, unidad: String) {
        registrar(
            nombre: "publicacion_creada",
            parametros: [
                "categoria": categoria,
                "unidad": unidad
            ]
        )
    }

    static func registrarSolicitudCreada(cantidad: Double, unidad: String) {
        registrar(
            nombre: "solicitud_creada",
            parametros: [
                "cantidad": cantidad,
                "unidad": unidad
            ]
        )
    }

    static func registrarSolicitudAceptada() {
        registrar(nombre: "solicitud_aceptada")
    }

    static func registrarSolicitudRechazada() {
        registrar(nombre: "solicitud_rechazada")
    }

    private static func registrar(nombre: String, parametros: [String: Any] = [:]) {
        #if canImport(FirebaseAnalytics)
        guard configurado else { return }
        Analytics.logEvent(nombre, parameters: parametros)
        #endif
    }
}
