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
        tableView.dataSource = self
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
                tableView.reloadData()
            case .error(let mensaje):
                indicadorCarga.stopAnimating()
                mostrarAlertaFoodLink(mensaje: mensaje)
            case .inactivo:
                break
            }
        }
    }
}

extension MisSolicitudesViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { items.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CellID.solicitud, for: indexPath)
        let item = items[indexPath.row]
        var content = cell.defaultContentConfiguration()
        content.text = item.publicacionTitulo
        content.secondaryText = "\(item.cantidadSolicitada.formatted()) \(item.unidad) · \(item.estado.rawValue)"
        cell.contentConfiguration = content
        return cell
    }
}
