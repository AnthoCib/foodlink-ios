import UIKit
import FoodLinkCore

extension UIViewController {
    func mostrarAlertaFoodLink(
        titulo: String = "FoodLink",
        mensaje: String,
        completion: (() -> Void)? = nil
    ) {
        let alerta = UIAlertController(title: titulo, message: mensaje, preferredStyle: .alert)
        alerta.addAction(UIAlertAction(title: "Aceptar", style: .default) { _ in completion?() })
        present(alerta, animated: true)
    }

    func configurarBotonCerrarSesion() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Salir",
            style: .plain,
            target: self,
            action: #selector(cerrarSesionFoodLink)
        )
    }

    @objc private func cerrarSesionFoodLink() {
        Task { @MainActor in
            let casoUso = CerrarSesionCasoUso(
                repositorio: AppDependencies.container.autenticacion,
                almacenSesion: AppDependencies.container.almacenSesion
            )
            do {
                try await casoUso.ejecutar()
                StoryboardRouter.replaceRootWithLogin(from: self)
            } catch {
                if (try? AppDependencies.container.almacenSesion.obtener()) == nil {
                    StoryboardRouter.replaceRootWithLogin(from: self)
                } else {
                    mostrarAlertaFoodLink(mensaje: error.localizedDescription)
                }
            }
        }
    }
}
