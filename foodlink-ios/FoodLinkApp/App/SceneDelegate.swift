import UIKit
import FoodLinkCore

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    private var coordinador: CoordinadorAplicacion?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        let dependencias = ContenedorDependencias.mocks(onboardingCompletado: true)
        let coordinador = CoordinadorAplicacion(window: window, dependencias: dependencias)
        self.window = window
        self.coordinador = coordinador
        coordinador.iniciar()
    }
}
