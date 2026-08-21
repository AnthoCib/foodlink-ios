import UIKit
import FoodLinkCore

final class InicioDonanteViewController: UIViewController {
    private lazy var viewModel = AppDependencies.container.crearInicioDonanteViewModel()

    @IBOutlet weak var lblSaludo: UILabel!
    @IBOutlet weak var lblPublicaciones: UILabel!
    @IBOutlet weak var lblSolicitudesPendientes: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Inicio"
        aplicarFondoFoodLink()
        configurarEstilo()
        configurarBotonCerrarSesion()
        cargarSaludo()
        configurarBindings()
    }

    private func configurarEstilo() {
        guard let stackPrincipal = lblSaludo.superview as? UIStackView,
              let stackImpacto = lblPublicaciones.superview as? UIStackView else { return }

        stackPrincipal.spacing = 14
        lblSaludo.textAlignment = .left
        lblSaludo.font = .preferredFont(forTextStyle: .largeTitle)
        (stackPrincipal.arrangedSubviews.dropFirst().first as? UILabel)?.textColor = .secondaryLabel
        configurarCardImpacto(stackImpacto)

        let botones = stackPrincipal.arrangedSubviews.compactMap { $0 as? UIButton }
        if let publicar = botones.first {
            EstiloFoodLink.aplicarBotonDashboard(publicar)
        }
        if let solicitudes = botones.dropFirst().first {
            EstiloFoodLink.aplicarBotonSecundario(solicitudes)
        }

        let tituloAccesos = stackPrincipal.arrangedSubviews
            .compactMap { $0 as? UILabel }
            .first { $0 !== lblSaludo && $0.text == "¿Qué quieres hacer?" }
        tituloAccesos?.text = "Accesos rápidos"
        tituloAccesos?.font = .preferredFont(forTextStyle: .headline)
    }

    private func configurarCardImpacto(_ stack: UIStackView) {
        stack.arrangedSubviews.forEach {
            stack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        stack.backgroundColor = EstiloFoodLink.verde
        stack.layer.cornerRadius = 18
        stack.layer.cornerCurve = .continuous
        stack.clipsToBounds = true
        stack.isLayoutMarginsRelativeArrangement = true
        stack.directionalLayoutMargins = NSDirectionalEdgeInsets(
            top: 16, leading: 16, bottom: 16, trailing: 16
        )
        stack.constraints
            .filter { $0.firstAttribute == .height && $0.relation == .equal }
            .forEach { $0.constant = 152 }

        let titulo = UILabel()
        titulo.text = "Tu impacto"
        titulo.font = .preferredFont(forTextStyle: .headline)
        titulo.textColor = .white

        let metricas = UIStackView(arrangedSubviews: [
            crearMetrica(titulo: "Publicaciones", valor: lblPublicaciones),
            crearMetrica(titulo: "Solicitudes pendientes", valor: lblSolicitudesPendientes)
        ])
        metricas.axis = .horizontal
        metricas.distribution = .fillEqually
        metricas.spacing = 16

        stack.axis = .vertical
        stack.alignment = .fill
        stack.spacing = 12
        stack.addArrangedSubview(titulo)
        stack.addArrangedSubview(metricas)
    }

    private func crearMetrica(titulo: String, valor: UILabel) -> UIStackView {
        let etiqueta = UILabel()
        etiqueta.text = titulo
        etiqueta.font = .preferredFont(forTextStyle: .caption1)
        etiqueta.textColor = UIColor.white.withAlphaComponent(0.82)
        etiqueta.numberOfLines = 2

        valor.font = .preferredFont(forTextStyle: .title1)
        valor.textColor = .white

        let stack = UIStackView(arrangedSubviews: [valor, etiqueta])
        stack.axis = .vertical
        stack.spacing = 2
        return stack
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        Task { await viewModel.cargar() }
    }

    @IBAction func publicarTocado(_ sender: UIButton) {
        tabBarController?.selectedIndex = TabIndex.segundo
    }

    @IBAction func solicitudesRecibidasTocado(_ sender: Any) {
        tabBarController?.selectedIndex = TabIndex.tercero
    }

    private func cargarSaludo() {
        let nombre = (try? AppDependencies.container.almacenSesion.obtener())?.usuario.nombre ?? ""
        let primerNombre = nombre.split(separator: " ").first.map(String.init) ?? ""
        lblSaludo.text = primerNombre.isEmpty ? "Hola " : "Hola, \(primerNombre) "
    }

    private func configurarBindings() {
        viewModel.alCambiarEstado = { [weak self] estado in
            guard let self else { return }
            switch estado {
            case .exito(let data):
                lblPublicaciones.text = "\(data.donacionesRecientes.count)"
                lblSolicitudesPendientes.text = "\(data.solicitudesPendientes)"
            case .error:
                lblPublicaciones.text = "0"
                lblSolicitudesPendientes.text = "0"
            case .inactivo, .cargando:
                break
            }
        }
    }
}
