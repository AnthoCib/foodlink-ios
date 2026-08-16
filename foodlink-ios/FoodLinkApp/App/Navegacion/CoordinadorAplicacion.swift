import UIKit
import FoodLinkCore

@MainActor
final class CoordinadorAplicacion {
    private let window: UIWindow
    private let dependencias: ContenedorDependencias

    init(window: UIWindow, dependencias: ContenedorDependencias) {
        self.window = window
        self.dependencias = dependencias
    }

    func iniciar() {
        mostrarSplash()
        window.makeKeyAndVisible()
    }

    private func mostrarSplash() {
        let controlador: SplashViewController = StoryboardRouter.instantiate(
            StoryboardID.splash
        )
        controlador.configurar(
            viewModel: dependencias.crearSplashViewModel()
        ) { [weak self] ruta in
            self?.mostrar(ruta)
        }
        StoryboardRouter.replaceRoot(with: controlador, in: window, animated: false)
    }

    private func mostrar(_ ruta: RutaInicial) {
        switch ruta {
        case .onboarding:
            let controlador: OnboardingViewController = StoryboardRouter.instantiate(
                StoryboardID.onboarding
            )
            controlador.configurar(
                viewModel: dependencias.crearOnboardingViewModel()
            ) { [weak self] in
                self?.mostrar(.inicioSesion)
            }
            StoryboardRouter.replaceRoot(with: controlador, in: window)

        case .inicioSesion:
            let controlador: InicioSesionViewController = StoryboardRouter.instantiate(
                StoryboardID.login
            )
            controlador.configurar(
                viewModel: dependencias.crearInicioSesionViewModel()
            ) { [weak self] sesion in
                self?.mostrarSesion(sesion)
            }
            StoryboardRouter.replaceRoot(with: controlador, in: window)

        case .inicioReceptor:
            StoryboardRouter.replaceRoot(
                with: StoryboardID.receptorTabBar,
                in: window
            )

        case .inicioDonante:
            StoryboardRouter.replaceRoot(
                with: StoryboardID.donanteTabBar,
                in: window
            )

        case .rolNoSoportado:
            manejarRolNoSoportado()
        }
    }

    private func mostrarSesion(_ sesion: SesionUsuario) {
        switch sesion.usuario.rol {
        case .receptor:
            mostrar(.inicioReceptor)
        case .donante:
            mostrar(.inicioDonante)
        case .administrador:
            manejarRolNoSoportado()
        }
    }

    private func manejarRolNoSoportado() {
        do {
            try dependencias.almacenSesion.limpiar()
        } catch {
            assertionFailure("No se pudo limpiar una sesión con rol no soportado: \(error)")
        }
        mostrar(.inicioSesion)
    }
}
