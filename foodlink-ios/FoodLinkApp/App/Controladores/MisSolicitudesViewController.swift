import UIKit
import FoodLinkCore

final class MisSolicitudesViewController: UIViewController {

    @IBOutlet weak var segmentedControl: UISegmentedControl!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var indicadorCarga: UIActivityIndicatorView!
    
    private lazy var viewModel = AppDependencies.container.crearMisSolicitudesViewModel()
    private var items: [SolicitudDonacion] = []
    private var cancelando = false

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Mis solicitudes"
        aplicarFondoFoodLink()
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 92
        tableView.separatorStyle = .none
        tableView.backgroundColor = .clear
        EstiloFoodLink.aplicarSegmentos(segmentedControl)
        segmentedControl.setTitle("Activas", forSegmentAt: 0)
        segmentedControl.setTitle("Aceptadas", forSegmentAt: 1)
        segmentedControl.setTitle("Canceladas", forSegmentAt: 2)
        segmentedControl.selectedSegmentIndex = 0
        indicadorCarga.hidesWhenStopped = true
        configurarBindings()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        Task { await viewModel.cargar() }
    }


    @IBAction func segmentoCambio(_ sender: UISegmentedControl) {
        let segmento: SegmentoSolicitudes
        switch sender.selectedSegmentIndex {
        case 1: segmento = .completadas
        case 2: segmento = .canceladas
        default: segmento = .activas
        }
        Task { await viewModel.seleccionar(segmento) }
    }

    private func configurarBindings() {
        viewModel.alCambiarEstado = { [weak self] estado in
            guard let self else { return }
            switch estado {
            case .cargando:
                indicadorCarga.startAnimating()
            case .exito(let solicitudes):
                indicadorCarga.stopAnimating()
                items = solicitudes
                actualizarEstadoVacio()
                tableView.reloadData()
            case .error(let mensaje):
                indicadorCarga.stopAnimating()
                items = []
                actualizarEstadoVacio()
                mostrarAlertaFoodLink(mensaje: mensaje)
            case .inactivo:
                break
            }
        }

        viewModel.alCancelar = { [weak self] _ in
            self?.presentedViewController?.dismiss(animated: false)
        }

        viewModel.alMostrarMensaje = { [weak self] mensaje in
            guard let self else { return }
            cancelando = false
            indicadorCarga.stopAnimating()
            tableView.isUserInteractionEnabled = true
            mostrarAlertaFoodLink(mensaje: mensaje)
        }
    }

    private func actualizarEstadoVacio() {
        // El texto final se establece debajo para mantener el mensaje legible en cualquier consola.
        guard items.isEmpty else {
            tableView.backgroundView = nil
            return
        }

        let mensaje = UILabel()
        mensaje.text = "Aún no tienes solicitudes."
        mensaje.textColor = .secondaryLabel
        mensaje.textAlignment = .center
        mensaje.numberOfLines = 0
        mensaje.font = .preferredFont(forTextStyle: .body)
        tableView.backgroundView = mensaje
    }
}

extension MisSolicitudesViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { items.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CellID.solicitud, for: indexPath)
        let item = items[indexPath.row]
        var content = cell.defaultContentConfiguration()
        content.text = item.publicacionTitulo
        content.secondaryText = "\(item.cantidadSolicitada.formatted()) \(item.unidad) · \(item.fechaCreacion.formatted(date: .abbreviated, time: .omitted))"
        content.secondaryTextProperties.numberOfLines = 2
        content.image = UIImage(systemName: "doc.text.fill")
        content.imageProperties.tintColor = EstiloFoodLink.verde
        content.directionalLayoutMargins = NSDirectionalEdgeInsets(
            top: 12, leading: 18, bottom: 12, trailing: 12
        )
        cell.contentConfiguration = content
        cell.backgroundColor = .clear
        let badge = UILabel(frame: CGRect(x: 0, y: 0, width: 76, height: 28))
        badge.text = textoEstado(item.estado)
        EstiloFoodLink.configurarBadge(badge, estado: item.estado)
        cell.accessoryView = badge
        EstiloFoodLink.aplicarCard(cell.contentView)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard items.indices.contains(indexPath.row) else { return }
        let item = items[indexPath.row]
        presentarDetalleSolicitud(
            item,
            perspectiva: .receptor,
            alCancelar: item.estado == .pendiente ? { [weak self] in
                self?.cancelar(item)
            } : nil
        )
    }

    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {
        guard items.indices.contains(indexPath.row) else { return nil }
        let item = items[indexPath.row]
        guard item.estado == .pendiente, !cancelando else { return nil }

        let cancelar = UIContextualAction(
            style: .destructive,
            title: "Cancelar"
        ) { [weak self] _, _, completion in
            self?.confirmarCancelacion(item)
            completion(true)
        }
        return UISwipeActionsConfiguration(actions: [cancelar])
    }
}

private extension MisSolicitudesViewController {
    func confirmarCancelacion(_ item: SolicitudDonacion) {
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
            self?.cancelar(item)
        })
        present(alerta, animated: true)
    }

    func cancelar(_ item: SolicitudDonacion) {
        guard !cancelando else { return }
        cancelando = true
        indicadorCarga.startAnimating()
        tableView.isUserInteractionEnabled = false
        Task { await viewModel.cancelar(id: item.id) }
    }

    func textoEstado(_ estado: EstadoSolicitud) -> String {
        switch estado {
        case .pendiente: return "Pendiente"
        case .aceptada: return "Aceptada"
        case .rechazada: return "Rechazada"
        case .cancelada: return "Cancelada"
        case .expirada: return "Expirada"
        }
    }
}
