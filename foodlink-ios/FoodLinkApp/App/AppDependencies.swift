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
