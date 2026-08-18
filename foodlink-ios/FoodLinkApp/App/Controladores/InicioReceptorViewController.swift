import UIKit
import FoodLinkCore

final class InicioReceptorViewController: UIViewController {

    private lazy var viewModel =
        AppDependencies.container.crearInicioReceptorViewModel()

    private lazy var solicitudesViewModel =
        AppDependencies.container.crearMisSolicitudesViewModel()

 
    @IBOutlet weak var lblSaludo: UILabel!
    @IBOutlet weak var lblAlimentosDisponibles: UILabel!
    @IBOutlet weak var lblSolicitudesActivas: UILabel!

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
        guard let stackPrincipal = lblSaludo.superview as? UIStackView else { return }

        stackPrincipal.spacing = 14
        lblSaludo.textAlignment = .left
        lblSaludo.font = .preferredFont(forTextStyle: .largeTitle)
        (stackPrincipal.arrangedSubviews.dropFirst().first as? UILabel)?.textColor = .secondaryLabel

        if let stackImpacto = lblAlimentosDisponibles.superview as? UIStackView,
           let card = stackImpacto.superview {
            configurarCardImpacto(card: card, stack: stackImpacto, stackPrincipal: stackPrincipal)
        }

        let botones = stackPrincipal.arrangedSubviews.compactMap { $0 as? UIButton }
        if let explorar = botones.first {
            EstiloFoodLink.aplicarBotonDashboard(explorar)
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

    private func configurarCardImpacto(
        card: UIView,
        stack: UIStackView,
        stackPrincipal: UIStackView
    ) {
        if stackPrincipal.arrangedSubviews.contains(where: { $0 === lblSolicitudesActivas }) {
            stackPrincipal.removeArrangedSubview(lblSolicitudesActivas)
            lblSolicitudesActivas.removeFromSuperview()
        }

        stack.arrangedSubviews.forEach {
            stack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        card.backgroundColor = EstiloFoodLink.verde
        card.layer.cornerRadius = 18
        card.layer.cornerCurve = .continuous
        card.clipsToBounds = true
        card.constraints
            .filter { $0.firstAttribute == .height && $0.relation == .equal }
            .forEach { $0.constant = 150 }

        let titulo = UILabel()
        titulo.text = "Tu impacto"
        titulo.font = .preferredFont(forTextStyle: .headline)
        titulo.textColor = .white

        let metricas = UIStackView(arrangedSubviews: [
            crearMetrica(titulo: "Alimentos disponibles", valor: lblAlimentosDisponibles),
            crearMetrica(titulo: "Solicitudes activas", valor: lblSolicitudesActivas)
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
        Task {
            async let home: Void = viewModel.cargar()
            async let requests: Void = solicitudesViewModel.cargar()
            _ = await (home, requests)
        }
    }

    // STORYBOARD ACTION: Explorar alimentos -> Touch Up Inside
    @IBAction func explorarTocado(_ sender: UIButton) {
        tabBarController?.selectedIndex = TabIndex.segundo
    }

    // STORYBOARD ACTION: Mis solicitudes -> Touch Up Inside
    @IBAction func solicitudesTocado(_ sender: UIButton) {
        tabBarController?.selectedIndex = TabIndex.tercero
    }

    private func cargarSaludo() {
        let nombre = (try? AppDependencies.container.almacenSesion.obtener())?.usuario.nombre ?? ""
        let primerNombre = nombre.split(separator: " ").first.map(String.init) ?? ""
        lblSaludo.text = primerNombre.isEmpty ? "Hola 👋" : "Hola, \(primerNombre) 👋"
    }

    private func configurarBindings() {
        viewModel.alCambiarEstado = { [weak self] estado in
            guard let self else { return }
            switch estado {
            case .exito(let data):
                lblAlimentosDisponibles.text = "\(data.publicacionesCercanas.count)"
            case .error(let mensaje):
                mostrarAlertaFoodLink(mensaje: mensaje)
            case .inactivo, .cargando:
                break
            }
        }

        solicitudesViewModel.alCambiarEstado = { [weak self] estado in
            guard let self else { return }
            switch estado {
            case .exito(let solicitudes):
                lblSolicitudesActivas.text = "\(solicitudes.count)"
            case .error:
                lblSolicitudesActivas.text = "0"
            case .inactivo, .cargando:
                break
            }
        }
    }
}
