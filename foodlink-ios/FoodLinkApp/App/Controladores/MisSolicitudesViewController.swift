import UIKit
import FoodLinkCore

final class MisSolicitudesViewController: UIViewController {

    @IBOutlet weak var segmentedControl: UISegmentedControl!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var indicadorCarga: UIActivityIndicatorView!
    
    private lazy var viewModel = AppDependencies.container.crearMisSolicitudesViewModel()
    private var items: [SolicitudDonacion] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Mis solicitudes"
        aplicarFondoFoodLink()
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 76
        tableView.separatorStyle = .none
        tableView.backgroundColor = .clear
        segmentedControl.selectedSegmentTintColor = EstiloFoodLink.verdeSuave
        segmentedControl.setTitle("Pendientes", forSegmentAt: 0)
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
        content.secondaryText = "\(item.cantidadSolicitada.formatted()) \(item.unidad) - \(textoEstado(item.estado))"
        content.image = UIImage(systemName: "doc.text.fill")
        content.imageProperties.tintColor = EstiloFoodLink.verde
        cell.contentConfiguration = content
        cell.accessoryType = .disclosureIndicator
        EstiloFoodLink.aplicarCard(cell.contentView)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard items.indices.contains(indexPath.row) else { return }
        presentarDetalleSolicitud(items[indexPath.row], perspectiva: .receptor)
    }
}

private extension MisSolicitudesViewController {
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
