import UIKit
import FoodLinkCore

enum EstiloFoodLink {
    static let verde = UIColor(red: 0.12, green: 0.55, blue: 0.31, alpha: 1)
    static let verdeSuave = UIColor(red: 0.91, green: 0.97, blue: 0.93, alpha: 1)
    static let fondo = UIColor.systemGroupedBackground

    static func aplicarBotonPrimario(_ boton: UIButton) {
        var configuracion = boton.configuration ?? .filled()
        configuracion.baseBackgroundColor = verde
        configuracion.baseForegroundColor = .white
        configuracion.cornerStyle = .large
        configuracion.contentInsets = NSDirectionalEdgeInsets(
            top: 14,
            leading: 20,
            bottom: 14,
            trailing: 20
        )
        boton.configuration = configuracion
        boton.titleLabel?.font = .preferredFont(forTextStyle: .headline)
    }

    static func aplicarBotonDashboard(_ boton: UIButton) {
        var configuracion = UIButton.Configuration.filled()
        configuracion.title = boton.configuration?.title ?? boton.title(for: .normal)
        configuracion.baseBackgroundColor = verde
        configuracion.baseForegroundColor = .white
        configuracion.cornerStyle = .fixed
        configuracion.background.cornerRadius = 13
        configuracion.contentInsets = NSDirectionalEdgeInsets(
            top: 13,
            leading: 20,
            bottom: 13,
            trailing: 20
        )
        boton.configuration = configuracion
        boton.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        boton.configurationUpdateHandler = { boton in
            var estado = boton.configuration
            estado?.baseBackgroundColor = boton.isEnabled
                ? verde
                : verde.withAlphaComponent(0.48)
            estado?.baseForegroundColor = UIColor.white.withAlphaComponent(
                boton.isEnabled ? 1 : 0.82
            )
            boton.configuration = estado
        }
    }

    static func aplicarBotonSecundario(_ boton: UIButton) {
        var configuracion = UIButton.Configuration.tinted()
        configuracion.title = boton.configuration?.title ?? boton.title(for: .normal)
        configuracion.image = UIImage(systemName: "arrow.right")
        configuracion.imagePlacement = .trailing
        configuracion.imagePadding = 8
        configuracion.baseForegroundColor = verde
        configuracion.baseBackgroundColor = .secondarySystemBackground
        configuracion.cornerStyle = .fixed
        configuracion.background.cornerRadius = 13
        configuracion.background.strokeColor = UIColor.separator.withAlphaComponent(0.3)
        configuracion.background.strokeWidth = 1
        boton.configuration = configuracion
    }

    static func aplicarCampo(_ campo: UITextField) {
        campo.borderStyle = .none
        campo.backgroundColor = UIColor.secondarySystemBackground.withAlphaComponent(0.72)
        campo.layer.cornerRadius = 12
        campo.layer.borderWidth = 1
        campo.layer.borderColor = UIColor.separator.withAlphaComponent(0.35).cgColor
        campo.clipsToBounds = true
        campo.textColor = .label
        campo.tintColor = verde

        let margenIzquierdo = UIView(frame: CGRect(x: 0, y: 0, width: 14, height: 1))
        campo.leftView = margenIzquierdo
        campo.leftViewMode = .always
        campo.attributedPlaceholder = NSAttributedString(
            string: campo.placeholder ?? "",
            attributes: [.foregroundColor: UIColor.placeholderText]
        )

        campo.constraints
            .filter { $0.firstAttribute == .height && $0.relation == .equal }
            .forEach { $0.constant = max($0.constant, 50) }
    }

    static func aplicarCampo(_ vista: UIView) {
        vista.backgroundColor = .secondarySystemBackground
        vista.layer.cornerRadius = 12
        vista.layer.borderWidth = 1
        vista.layer.borderColor = UIColor.separator.withAlphaComponent(0.35).cgColor
        vista.clipsToBounds = true
    }

    static func aplicarCard(_ vista: UIView) {
        vista.backgroundColor = .secondarySystemGroupedBackground
        vista.layer.cornerRadius = 16
        vista.layer.cornerCurve = .continuous
        vista.layer.borderWidth = 1
        vista.layer.borderColor = UIColor.separator.withAlphaComponent(0.18).cgColor
        vista.clipsToBounds = true
    }

    static func imagenPrincipal(de publicacion: PublicacionAlimento) -> UIImage {
        if let datos = publicacion.imagenPrincipalDatos,
           let imagen = UIImage(data: datos) {
            return imagen
        }

        if let url = publicacion.imagenesURL.first,
           url.scheme == "foodlink-asset",
           let nombre = url.host,
           let imagen = UIImage(named: nombre) {
            return imagen
        }

        return placeholder(categoria: publicacion.categoria)
    }

    static func placeholder(categoria: CategoriaAlimento? = nil) -> UIImage {
        let simbolo = categoria?.icono ?? "takeoutbag.and.cup.and.straw.fill"
        let configuracion = UIImage.SymbolConfiguration(pointSize: 42, weight: .medium)
        let icono = UIImage(systemName: simbolo, withConfiguration: configuracion)
            ?? UIImage(systemName: "leaf.fill", withConfiguration: configuracion)!
        let formato = UIGraphicsImageRendererFormat()
        formato.scale = UIScreen.main.scale
        return UIGraphicsImageRenderer(size: CGSize(width: 320, height: 220), format: formato)
            .image { contexto in
                verdeSuave.setFill()
                contexto.fill(CGRect(x: 0, y: 0, width: 320, height: 220))
                verde.setFill()
                icono.withTintColor(verde, renderingMode: .alwaysOriginal).draw(
                    in: CGRect(x: 128, y: 78, width: 64, height: 64)
                )
            }
    }
}

extension UIViewController {
    func aplicarFondoFoodLink() {
        view.backgroundColor = EstiloFoodLink.fondo
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.largeTitleDisplayMode = .automatic
    }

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
