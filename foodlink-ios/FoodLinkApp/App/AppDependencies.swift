import Foundation
import FoodLinkCore

enum AppDependencies {

    // MARK: - Persistencia

    static let sessionStore:
        any AlmacenSesion =
            AlmacenSesionCoreData()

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
}
