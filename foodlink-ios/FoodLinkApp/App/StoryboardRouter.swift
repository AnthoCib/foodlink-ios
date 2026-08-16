import UIKit
import FoodLinkCore

enum StoryboardRouter {
    static func instantiate<T: UIViewController>(
        _ id: String,
        as type: T.Type = T.self
    ) -> T {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let controller = storyboard.instantiateViewController(withIdentifier: id) as? T else {
            fatalError("Storyboard ID '\(id)' no está asociado a \(T.self). Revisa Main.storyboard.")
        }
        return controller
    }

    static func replaceRoot(with storyboardID: String, from source: UIViewController) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let destination = storyboard.instantiateViewController(withIdentifier: storyboardID)

        guard let window = currentWindow(from: source) else {
            assertionFailure("No se encontró UIWindow para cambiar la raíz.")
            return
        }

        UIView.transition(
            with: window,
            duration: 0.25,
            options: .transitionCrossDissolve,
            animations: {
                window.rootViewController = destination
            }
        )
    }

    static func currentWindow(from source: UIViewController? = nil) -> UIWindow? {
        if let window = source?.viewIfLoaded?.window { return window }
        return UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: { $0.isKeyWindow })
    }

    static func rootID(for session: SesionUsuario) -> String {
        switch session.usuario.rol {
        case .receptor: return StoryboardID.receptorTabBar
        case .donante: return StoryboardID.donanteTabBar
        case .administrador: return StoryboardID.login
        }
    }
}
