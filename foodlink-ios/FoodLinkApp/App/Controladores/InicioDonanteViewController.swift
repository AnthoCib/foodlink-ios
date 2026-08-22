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
        if let subtitulo = stackPrincipal.arrangedSubviews.dropFirst().first as? UILabel {
            subtitulo.text = "¿Qué vas a compartir hoy?"
            subtitulo.textColor = .secondaryLabel
        }
        configurarCardImpacto(stackImpacto)

        let botones = stackPrincipal.arrangedSubviews.compactMap { $0 as? UIButton }
        if let publicar = botones.first {
            EstiloFoodLink.aplicarAccesoHome(publicar, simbolo: "plus.circle")
        }
        if let solicitudes = botones.dropFirst().first {
            EstiloFoodLink.aplicarAccesoHome(solicitudes, simbolo: "person.2")
        }
        if botones.count >= 2 {
            agruparAccesos(botones[0], botones[1], en: stackPrincipal)
        }

        let tituloAccesos = stackPrincipal.arrangedSubviews
            .compactMap { $0 as? UILabel }
            .first { $0 !== lblSaludo && $0.text == "¿Qué quieres hacer?" }
        tituloAccesos?.text = "¿Qué quieres hacer?"
        tituloAccesos?.font = .preferredFont(forTextStyle: .headline)
    }

    private func agruparAccesos(_ primero: UIButton, _ segundo: UIButton, en stack: UIStackView) {
        guard let indice = stack.arrangedSubviews.firstIndex(of: primero) else { return }
        [primero, segundo].forEach {
            $0.constraints
                .filter { $0.firstAttribute == .height && $0.relation == .equal }
                .forEach { $0.isActive = false }
            stack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }
        let accesos = UIStackView(arrangedSubviews: [primero, segundo])
        accesos.axis = .horizontal
        accesos.distribution = .fillEqually
        accesos.spacing = 12
        accesos.heightAnchor.constraint(equalToConstant: 112).isActive = true
        stack.insertArrangedSubview(accesos, at: indice)
    }

    private func configurarCardImpacto(_ stack: UIStackView) {
        stack.arrangedSubviews.forEach {
            stack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        stack.backgroundColor = EstiloFoodLink.verde
        stack.layer.cornerRadius = 18
        stack.layer.cornerCurve = .continuous
        stack.layer.shadowColor = EstiloFoodLink.verdeOscuro.cgColor
        stack.layer.shadowOpacity = 0.16
        stack.layer.shadowRadius = 12
        stack.layer.shadowOffset = CGSize(width: 0, height: 6)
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

        let encabezado = UIStackView(arrangedSubviews: [titulo, EstiloFoodLink.crearIconoHero("heart.fill")])
        encabezado.axis = .horizontal
        encabezado.alignment = .center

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
        stack.addArrangedSubview(encabezado)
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
