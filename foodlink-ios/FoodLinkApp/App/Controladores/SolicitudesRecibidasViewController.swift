import UIKit
import FoodLinkCore

final class SolicitudesRecibidasViewController: UIViewController {
    // STORYBOARD OUTLETS
    @IBOutlet weak var segmentedControl: UISegmentedControl!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var indicadorCarga: UIActivityIndicatorView!

    private lazy var viewModel = AppDependencies.container.crearSolicitudesRecibidasViewModel()
    private var items: [SolicitudDonacion] = []
    private var respondiendo = false

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Solicitudes recibidas"
        aplicarFondoFoodLink()
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 82
        tableView.separatorStyle = .none
        tableView.backgroundColor = .clear
        segmentedControl.selectedSegmentTintColor = EstiloFoodLink.verdeSuave
        segmentedControl.setTitle("Pendientes", forSegmentAt: 0)
        segmentedControl.setTitle("Respondidas", forSegmentAt: 1)
        segmentedControl.selectedSegmentIndex = 0
        indicadorCarga.hidesWhenStopped = true
        configurarBindings()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        Task { await viewModel.cargar() }
    }

    // STORYBOARD ACTION: Value Changed del segmentedControl
    @IBAction func segmentoCambio(_ sender: UISegmentedControl) {
        viewModel.mostrarPendientes = sender.selectedSegmentIndex == 0
        Task { await viewModel.cargar() }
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

        viewModel.alMostrarMensaje = { [weak self] mensaje in
            self?.respondiendo = false
            self?.indicadorCarga.stopAnimating()
            self?.tableView.isUserInteractionEnabled = true
            if mensaje.hasPrefix("Solicitud aceptada") {
                AnalyticsFoodLink.registrarSolicitudAceptada()
            } else if mensaje.hasPrefix("Solicitud rechazada") {
                AnalyticsFoodLink.registrarSolicitudRechazada()
            }
            self?.mostrarAlertaFoodLink(mensaje: mensaje)
        }

        viewModel.alResponder = { id, estado in
            AppDependencies.registrarRespuestaFirebase(solicitudId: id, estado: estado)
        }
    }

    private func actualizarEstadoVacio() {
        guard items.isEmpty else {
            tableView.backgroundView = nil
            return
        }

        let mensaje = UILabel()
        mensaje.text = "No hay solicitudes recibidas por el momento."
        mensaje.textColor = .secondaryLabel
        mensaje.textAlignment = .center
        mensaje.numberOfLines = 0
        mensaje.font = .preferredFont(forTextStyle: .body)
        tableView.backgroundView = mensaje
    }

    private func aceptar(_ item: SolicitudDonacion) {
        guard !respondiendo else { return }
        respondiendo = true
        indicadorCarga.startAnimating()
        tableView.isUserInteractionEnabled = false
        Task { await viewModel.aceptar(id: item.id) }
    }

    private func rechazar(_ item: SolicitudDonacion) {
        let alerta = UIAlertController(
            title: "Rechazar solicitud",
            message: "Indica el motivo del rechazo (máximo 500 caracteres).",
            preferredStyle: .alert
        )
        alerta.addTextField {
            $0.placeholder = "Motivo obligatorio"
            $0.autocapitalizationType = .sentences
        }
        alerta.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        alerta.addAction(UIAlertAction(title: "Rechazar", style: .destructive) { [weak self] _ in
            guard let self else { return }
            guard !self.respondiendo else { return }
            let motivo = alerta.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            guard !motivo.isEmpty, motivo.count <= 500 else {
                self.mostrarAlertaFoodLink(mensaje: "Ingresa un motivo de hasta 500 caracteres.")
                return
            }
            self.respondiendo = true
            self.indicadorCarga.startAnimating()
            self.tableView.isUserInteractionEnabled = false
            Task {
                await self.viewModel.rechazar(
                    id: item.id,
                    motivo: motivo
                )
            }
        })
        present(alerta, animated: true)
    }
}

extension SolicitudesRecibidasViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { items.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CellID.solicitudRecibida, for: indexPath)
        let item = items[indexPath.row]
        var content = cell.defaultContentConfiguration()
        content.text = item.solicitanteNombre
        content.secondaryText = "\(item.publicacionTitulo) - \(item.cantidadSolicitada.formatted()) \(item.unidad) - \(textoEstado(item.estado))"
        content.image = UIImage(systemName: "person.crop.circle.fill")
        content.imageProperties.tintColor = EstiloFoodLink.verde
        cell.contentConfiguration = content
        cell.accessoryType = .disclosureIndicator
        EstiloFoodLink.aplicarCard(cell.contentView)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard items.indices.contains(indexPath.row) else { return }
        presentarDetalleSolicitud(items[indexPath.row], perspectiva: .donante)
    }

    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {
        let item = items[indexPath.row]
        guard item.estado == .pendiente, !respondiendo else { return nil }

        let aceptar = UIContextualAction(style: .normal, title: "Aceptar") { [weak self] _, _, completion in
            self?.aceptar(item)
            completion(true)
        }
        aceptar.backgroundColor = .systemGreen

        let rechazar = UIContextualAction(style: .destructive, title: "Rechazar") { [weak self] _, _, completion in
            self?.rechazar(item)
            completion(true)
        }
        return UISwipeActionsConfiguration(actions: [rechazar, aceptar])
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
