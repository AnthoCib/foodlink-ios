import UIKit
import FoodLinkCore

enum EstiloFoodLink {
    static let verde = UIColor(red: 0.12, green: 0.55, blue: 0.31, alpha: 1)
    static let verdeOscuro = UIColor(red: 0.07, green: 0.37, blue: 0.20, alpha: 1)
    static let verdeSuave = UIColor(red: 0.91, green: 0.97, blue: 0.93, alpha: 1)
    static let tarjeta = UIColor { $0.userInterfaceStyle == .dark ? .secondarySystemBackground : .white }
    static let fondo = UIColor { rasgos in
        rasgos.userInterfaceStyle == .dark
            ? .systemGroupedBackground
            : UIColor(red: 0.97, green: 0.98, blue: 0.97, alpha: 1)
    }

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
        boton.layer.shadowColor = verdeOscuro.cgColor
        boton.layer.shadowOpacity = 0.14
        boton.layer.shadowRadius = 8
        boton.layer.shadowOffset = CGSize(width: 0, height: 4)
    }

    static func aplicarBotonDashboard(_ boton: UIButton) {
        var configuracion = UIButton.Configuration.filled()
        configuracion.title = boton.configuration?.title ?? boton.title(for: .normal)
        configuracion.image = iconoAcceso(titulo: configuracion.title)
        configuracion.imagePadding = 10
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

    static func aplicarAccesoRapido(_ boton: UIButton, simbolo: String) {
        var configuracion = UIButton.Configuration.plain()
        configuracion.title = boton.configuration?.title ?? boton.title(for: .normal)
        configuracion.image = UIImage(systemName: simbolo)
        configuracion.imagePlacement = .leading
        configuracion.imagePadding = 14
        configuracion.baseForegroundColor = verdeOscuro
        configuracion.contentInsets = NSDirectionalEdgeInsets(
            top: 17, leading: 18, bottom: 17, trailing: 18
        )
        configuracion.titleAlignment = .leading
        configuracion.background.backgroundColor = tarjeta
        configuracion.background.cornerRadius = 18
        configuracion.background.strokeColor = UIColor.separator.withAlphaComponent(0.12)
        configuracion.background.strokeWidth = 1
        boton.configuration = configuracion
        boton.contentHorizontalAlignment = .fill
        boton.layer.shadowColor = UIColor.black.cgColor
        boton.layer.shadowOpacity = 0.06
        boton.layer.shadowRadius = 10
        boton.layer.shadowOffset = CGSize(width: 0, height: 4)
    }

    static func aplicarAccesoHome(_ boton: UIButton, simbolo: String) {
        var configuracion = UIButton.Configuration.plain()
        configuracion.title = boton.configuration?.title ?? boton.title(for: .normal)
        configuracion.image = UIImage(systemName: simbolo)
        configuracion.imagePlacement = .top
        configuracion.imagePadding = 10
        configuracion.baseForegroundColor = verdeOscuro
        configuracion.contentInsets = NSDirectionalEdgeInsets(
            top: 16, leading: 10, bottom: 14, trailing: 10
        )
        configuracion.titleAlignment = .center
        configuracion.background.backgroundColor = tarjeta
        configuracion.background.cornerRadius = 18
        configuracion.background.strokeColor = UIColor.separator.withAlphaComponent(0.14)
        configuracion.background.strokeWidth = 1
        boton.configuration = configuracion
        boton.titleLabel?.font = .preferredFont(forTextStyle: .subheadline)
        boton.titleLabel?.numberOfLines = 2
        boton.titleLabel?.textAlignment = .center
        boton.layer.shadowColor = UIColor.black.cgColor
        boton.layer.shadowOpacity = 0.05
        boton.layer.shadowRadius = 8
        boton.layer.shadowOffset = CGSize(width: 0, height: 3)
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
        vista.backgroundColor = tarjeta
        vista.layer.cornerRadius = 18
        vista.layer.cornerCurve = .continuous
        vista.layer.borderWidth = 1
        vista.layer.borderColor = UIColor.separator.withAlphaComponent(0.18).cgColor
        vista.layer.shadowColor = UIColor.black.cgColor
        vista.layer.shadowOpacity = 0.055
        vista.layer.shadowRadius = 9
        vista.layer.shadowOffset = CGSize(width: 0, height: 3)
        vista.layer.masksToBounds = false
    }

    static func aplicarSegmentos(_ control: UISegmentedControl) {
        control.selectedSegmentTintColor = verde
        control.backgroundColor = .secondarySystemGroupedBackground
        control.setTitleTextAttributes([.foregroundColor: UIColor.secondaryLabel], for: .normal)
        control.setTitleTextAttributes(
            [.foregroundColor: UIColor.white, .font: UIFont.preferredFont(forTextStyle: .subheadline)],
            for: .selected
        )
    }


    static func crearIconoHero(_ simbolo: String) -> UIImageView {
        let vista = UIImageView(image: UIImage(systemName: simbolo))
        vista.contentMode = .scaleAspectFit
        vista.tintColor = .white
        vista.backgroundColor = UIColor.white.withAlphaComponent(0.16)
        vista.layer.cornerRadius = 18
        vista.clipsToBounds = true
        vista.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            vista.widthAnchor.constraint(equalToConstant: 48),
            vista.heightAnchor.constraint(equalToConstant: 48)
        ])
        return vista
    }

    static func configurarBadge(_ etiqueta: UILabel, estado: EstadoSolicitud) {
        etiqueta.font = .preferredFont(forTextStyle: .caption1)
        etiqueta.textAlignment = .center
        etiqueta.layer.cornerRadius = 9
        etiqueta.clipsToBounds = true
        etiqueta.textColor = colorEstado(estado)
        etiqueta.backgroundColor = colorEstado(estado).withAlphaComponent(0.12)
    }

    static func colorEstado(_ estado: EstadoSolicitud) -> UIColor {
        switch estado {
        case .pendiente: return .systemOrange
        case .aceptada: return verde
        case .rechazada: return .systemRed
        case .cancelada: return .systemGray
        case .expirada: return .systemPurple
        }
    }

    private static func iconoAcceso(titulo: String?) -> UIImage? {
        let texto = titulo?.lowercased() ?? ""
        if texto.contains("explorar") { return UIImage(systemName: "magnifyingglass") }
        if texto.contains("publicar") { return UIImage(systemName: "plus.circle.fill") }
        if texto.contains("solicitud") { return UIImage(systemName: "doc.text.fill") }
        return nil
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

enum PerspectivaDetalleSolicitud {
    case receptor
    case donante
}

final class DetalleSolicitudViewController: UIViewController {
    private let solicitud: SolicitudDonacion
    private let perspectiva: PerspectivaDetalleSolicitud
    private let alCancelar: (() -> Void)?

    init(
        solicitud: SolicitudDonacion,
        perspectiva: PerspectivaDetalleSolicitud,
        alCancelar: (() -> Void)? = nil
    ) {
        self.solicitud = solicitud
        self.perspectiva = perspectiva
        self.alCancelar = alCancelar
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("Usa init(solicitud:perspectiva:)")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Detalle de solicitud"
        view.backgroundColor = .systemGroupedBackground
        configurarContenido()
    }

    private func configurarContenido() {
        let scroll = UIScrollView()
        let stack = UIStackView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 14
        view.addSubview(scroll)
        scroll.addSubview(stack)

        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: scroll.frameLayoutGuide.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: scroll.frameLayoutGuide.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -24)
        ])

        let estado = etiquetaEstado()
        stack.addArrangedSubview(estado)
        if perspectiva == .donante {
            stack.addArrangedSubview(fila(titulo: "Solicitante", valor: solicitud.solicitanteNombre))
        }
        stack.addArrangedSubview(fila(titulo: "Publicación", valor: solicitud.publicacionTitulo))
        stack.addArrangedSubview(fila(
            titulo: "Cantidad",
            valor: "\(solicitud.cantidadSolicitada.formatted()) \(solicitud.unidad)"
        ))
        stack.addArrangedSubview(fila(
            titulo: "Beneficiarios",
            valor: "\(solicitud.beneficiariosEstimados)"
        ))
        stack.addArrangedSubview(fila(
            titulo: perspectiva == .donante ? "Fecha propuesta" : "Fecha de recojo propuesta",
            valor: solicitud.fechaRecojoPropuesta.formatted(date: .long, time: .shortened)
        ))
        if let mensaje = textoValido(solicitud.mensaje) {
            stack.addArrangedSubview(fila(
                titulo: perspectiva == .donante ? "Mensaje del receptor" : "Mensaje original",
                valor: mensaje
            ))
        }
        if solicitud.estado == .rechazada,
           let motivo = textoValido(solicitud.motivoRechazo) {
            stack.addArrangedSubview(fila(titulo: "Motivo de rechazo", valor: motivo))
        }
        if perspectiva == .receptor,
           solicitud.estado == .pendiente,
           alCancelar != nil {
            let boton = UIButton(type: .system)
            boton.setTitle("Cancelar solicitud", for: .normal)
            boton.setTitleColor(.systemRed, for: .normal)
            boton.addTarget(self, action: #selector(confirmarCancelacion), for: .touchUpInside)
            boton.heightAnchor.constraint(equalToConstant: 48).isActive = true
            stack.addArrangedSubview(boton)
        }
    }

    @objc private func confirmarCancelacion() {
        let alerta = UIAlertController(
            title: "Cancelar solicitud",
            message: "¿Deseas cancelar esta solicitud?",
            preferredStyle: .alert
        )
        alerta.addAction(UIAlertAction(title: "No", style: .cancel))
        alerta.addAction(UIAlertAction(
            title: "Cancelar solicitud",
            style: .destructive
        ) { [weak self] _ in
            self?.alCancelar?()
        })
        present(alerta, animated: true)
    }

    private func etiquetaEstado() -> UILabel {
        let etiqueta = UILabel()
        etiqueta.text = "  \(textoEstado(solicitud.estado))  "
        etiqueta.font = .preferredFont(forTextStyle: .headline)
        etiqueta.textColor = EstiloFoodLink.colorEstado(solicitud.estado)
        etiqueta.backgroundColor = EstiloFoodLink.colorEstado(solicitud.estado).withAlphaComponent(0.12)
        etiqueta.layer.cornerRadius = 10
        etiqueta.clipsToBounds = true
        etiqueta.textAlignment = .center
        etiqueta.heightAnchor.constraint(equalToConstant: 38).isActive = true
        return etiqueta
    }

    private func fila(titulo: String, valor: String) -> UIView {
        let tituloLabel = UILabel()
        tituloLabel.text = titulo
        tituloLabel.font = .preferredFont(forTextStyle: .caption1)
        tituloLabel.textColor = .secondaryLabel

        let valorLabel = UILabel()
        valorLabel.text = valor
        valorLabel.font = .preferredFont(forTextStyle: .body)
        valorLabel.textColor = .label
        valorLabel.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [tituloLabel, valorLabel])
        stack.axis = .vertical
        stack.spacing = 5
        stack.isLayoutMarginsRelativeArrangement = true
        stack.directionalLayoutMargins = NSDirectionalEdgeInsets(
            top: 14, leading: 14, bottom: 14, trailing: 14
        )
        EstiloFoodLink.aplicarCard(stack)
        return stack
    }

    private func textoValido(_ texto: String?) -> String? {
        guard let limpio = texto?.trimmingCharacters(in: .whitespacesAndNewlines),
              !limpio.isEmpty else { return nil }
        return limpio
    }

    private func textoEstado(_ estado: EstadoSolicitud) -> String {
        switch estado {
        case .pendiente: return "Pendiente"
        case .aceptada: return "Aceptada"
        case .rechazada: return "Rechazada"
        case .cancelada: return "Cancelada"
        case .expirada: return "Expirada"
        }
    }
}

extension UIViewController {
    func presentarDetalleSolicitud(
        _ solicitud: SolicitudDonacion,
        perspectiva: PerspectivaDetalleSolicitud,
        alCancelar: (() -> Void)? = nil
    ) {
        let detalle = DetalleSolicitudViewController(
            solicitud: solicitud,
            perspectiva: perspectiva,
            alCancelar: alCancelar
        )
        let navegacion = UINavigationController(rootViewController: detalle)
        detalle.navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .done,
            target: self,
            action: #selector(cerrarDetalleSolicitud)
        )
        if let sheet = navegacion.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
            sheet.prefersGrabberVisible = true
        }
        present(navegacion, animated: true)
    }

    @objc private func cerrarDetalleSolicitud() {
        presentedViewController?.dismiss(animated: true)
    }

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
