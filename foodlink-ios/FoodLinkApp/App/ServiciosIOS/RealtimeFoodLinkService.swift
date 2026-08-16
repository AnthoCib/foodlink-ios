import Foundation

#if canImport(FirebaseCore)
import FirebaseCore
#endif

#if canImport(FirebaseDatabase)
import FirebaseDatabase
#endif

struct ActividadFoodLink: Codable, Equatable {
    let online: Bool
    let rol: String
    let ultimaAccion: String
    let fecha: Date
}

protocol RealtimeFoodLinkActivityObservation: AnyObject {
    func detener()
}

protocol RealtimeFoodLinkServiceProtocol {
    var estaDisponible: Bool { get }

    func registrarActividad(
        usuarioId: String,
        rol: String,
        ultimaAccion: String,
        online: Bool
    ) async throws

    func observarActividad(
        usuarioId: String,
        alCambiar: @escaping (ActividadFoodLink?) -> Void
    ) throws -> RealtimeFoodLinkActivityObservation
}

final class RealtimeFoodLinkService: RealtimeFoodLinkServiceProtocol {
    private let rutaBase = "demo_actividad"

    var estaDisponible: Bool {
        #if canImport(FirebaseCore) && canImport(FirebaseDatabase)
        return FirebaseApp.app() != nil
        #else
        return false
        #endif
    }

    func registrarActividad(
        usuarioId: String,
        rol: String,
        ultimaAccion: String,
        online: Bool = true
    ) async throws {
        #if canImport(FirebaseCore) && canImport(FirebaseDatabase)
        let referencia = try referenciaParaUsuario(usuarioId)
        let datos: [String: Any] = [
            "online": online,
            "rol": rol,
            "ultimaAccion": ultimaAccion,
            "fecha": Date().timeIntervalSince1970
        ]

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            referencia.setValue(datos) { error, _ in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: ())
                }
            }
        }
        #else
        throw FirebaseFoodLinkError.noConfigurado
        #endif
    }

    func observarActividad(
        usuarioId: String,
        alCambiar: @escaping (ActividadFoodLink?) -> Void
    ) throws -> RealtimeFoodLinkActivityObservation {
        #if canImport(FirebaseCore) && canImport(FirebaseDatabase)
        let referencia = try referenciaParaUsuario(usuarioId)
        let handle = referencia.observe(.value) { snapshot in
            guard let datos = snapshot.value as? [String: Any] else {
                alCambiar(nil)
                return
            }

            alCambiar(try? FirebaseJSON.decode(ActividadFoodLink.self, from: datos))
        }
        return ObservacionRealtime(referencia: referencia, handle: handle)
        #else
        throw FirebaseFoodLinkError.noConfigurado
        #endif
    }

    #if canImport(FirebaseCore) && canImport(FirebaseDatabase)
    private func referenciaParaUsuario(_ usuarioId: String) throws -> DatabaseReference {
        guard FirebaseApp.app() != nil,
              !usuarioId.isEmpty,
              !usuarioId.contains("/") else {
            throw FirebaseFoodLinkError.noConfigurado
        }

        return Database.database()
            .reference()
            .child(rutaBase)
            .child(usuarioId)
    }

    private final class ObservacionRealtime: RealtimeFoodLinkActivityObservation {
        private let referencia: DatabaseReference
        private let handle: DatabaseHandle

        init(referencia: DatabaseReference, handle: DatabaseHandle) {
            self.referencia = referencia
            self.handle = handle
        }

        func detener() {
            referencia.removeObserver(withHandle: handle)
        }
    }
    #endif
}
