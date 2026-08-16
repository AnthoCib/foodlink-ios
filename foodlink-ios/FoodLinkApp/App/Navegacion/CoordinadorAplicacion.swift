import UIKit
import FoodLinkCore

final class CoordinadorAplicacion {
    private let window: UIWindow
    private let dependencias: ContenedorDependencias

    init(window: UIWindow, dependencias: ContenedorDependencias) {
        self.window = window
        self.dependencias = dependencias
    }

    func iniciar() {
        let storyboard = UIStoryboard(
            name: "Main", bundle: nil)
        
        guard let controladorInicial =
                storyboard.instantiateInitialViewController() else {
                    fatalError("No existe un controlador inicial en Main.storyboard")
                }
        
        window.rootViewController = controladorInicial
        window.makeKeyAndVisible()
    }
}
