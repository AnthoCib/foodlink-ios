import Foundation
import FoodLinkCore

enum AppDependencies {

    // MARK: - Persistencia

    static let sessionStore: any AlmacenSesion = {
        switch AppConfig.dataMode {
        case .remote: AlmacenSesionKeychain()
        case .mock, .firebase: AlmacenSesionCoreData()
        }
    }()

    static let preferences:
        any AlmacenPreferencias =
            AlmacenPreferenciasUserDefaults(
                defaultOnboardingCompleted: false
            )

    // MARK: - Estado Mock compartido

    static let mockState =
        EstadoFoodLinkMock()

    // MARK: - Infraestructura Firebase opcional

    // Estos servicios no reemplazan los repositorios mock del MVP.
    // Solo se crean como adaptadores iOS cuando una futura configuración
    // seleccione Firebase explícitamente.
    static let firestoreFoodLink =
        FirestoreFoodLinkService()

    static let realtimeFoodLink =
        RealtimeFoodLinkService()

    // MARK: - Container

    static let container:
        ContenedorDependencias = {

        switch AppConfig.dataMode {

        case .mock:

            return ContenedorDependencias.mocks(
                almacenSesion:
                    sessionStore,
                preferencias:
                    preferences,
                    estadoMock:
                    mockState
            )

        case .firebase:

            // La infraestructura Firebase queda opt-in. El flujo principal
            // continúa usando MOCK hasta implementar repositorios Firebase.
            return ContenedorDependencias.mocks(
                almacenSesion:
                    sessionStore,
                preferencias:
                    preferences,
                estadoMock:
                    mockState
            )

        case .remote:

            return ContenedorDependencias.remoto(
                urlBase:
                    AppConfig.apiBaseURL,
                almacenSesion:
                    sessionStore,
                preferencias:
                    preferences
            )
        }
    }()

    // MARK: - Firebase complementario del modo REMOTE

    @MainActor
    static func registrarLoginFirebase(_ sesion: SesionUsuario) {
        guard AppConfig.dataMode == .remote else { return }
        registrarActividadFirebase(usuario: sesion.usuario, accion: "login")
    }

    @MainActor
    static func registrarPublicacionFirebase(_ publicacion: PublicacionAlimento) {
        guard AppConfig.dataMode == .remote else { return }
        Task {
            do {
                if firestoreFoodLink.estaDisponible {
                    try await firestoreFoodLink.guardarPublicacionDemo(publicacion)
                }
            } catch {
                print("[FoodLink][Firebase] publicación REST confirmada; réplica omitida: \(error)")
            }
        }
        registrarActividadActualFirebase(accion: "publicacion_creada")
    }

    @MainActor
    static func registrarSolicitudFirebase(_ solicitud: SolicitudDonacion) {
        guard AppConfig.dataMode == .remote else { return }
        Task {
            do {
                if firestoreFoodLink.estaDisponible {
                    try await firestoreFoodLink.guardarSolicitudDemo(solicitud)
                }
            } catch {
                print("[FoodLink][Firebase] solicitud REST confirmada; réplica omitida: \(error)")
            }
        }
        registrarActividadActualFirebase(accion: "solicitud_creada")
    }

    @MainActor
    static func registrarRespuestaFirebase(solicitudId: UUID, estado: EstadoSolicitud) {
        guard AppConfig.dataMode == .remote else { return }
        Task {
            do {
                if firestoreFoodLink.estaDisponible {
                    // No replica el motivo de rechazo ni datos privados.
                    try await firestoreFoodLink.actualizarEstadoSolicitudDemo(
                        id: solicitudId,
                        estado: estado,
                        motivo: nil
                    )
                }
            } catch {
                print("[FoodLink][Firebase] respuesta REST confirmada; réplica omitida: \(error)")
            }
        }
        registrarActividadActualFirebase(
            accion: estado == .aceptada ? "solicitud_aceptada" : "solicitud_rechazada"
        )
    }

    @MainActor
    private static func registrarActividadActualFirebase(accion: String) {
        guard let usuario = try? sessionStore.obtener()?.usuario else { return }
        registrarActividadFirebase(usuario: usuario, accion: accion)
    }

    @MainActor
    private static func registrarActividadFirebase(usuario: UsuarioResumen, accion: String) {
        Task {
            do {
                if realtimeFoodLink.estaDisponible {
                    try await realtimeFoodLink.registrarActividad(
                        usuarioId: usuario.id.uuidString,
                        rol: usuario.rol.rawValue,
                        ultimaAccion: accion,
                        online: true
                    )
                }
            } catch {
                print("[FoodLink][Firebase] actividad complementaria omitida: \(error)")
            }
        }
    }
}
