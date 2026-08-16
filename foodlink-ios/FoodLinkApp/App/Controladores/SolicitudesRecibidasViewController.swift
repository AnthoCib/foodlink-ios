import UIKit
import FoodLinkCore

final class SolicitudesRecibidasViewController: UIViewController {
    // STORYBOARD OUTLETS
    @IBOutlet weak var segmentedControl: UISegmentedControl!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var indicadorCarga: UIActivityIndicatorView!

    private lazy var viewModel = AppDependencies.container.crearSolicitudesRecibidasViewModel()
    private var items: [SolicitudDonacion] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Solicitudes recibidas"
        tableView.dataSource = self
        tableView.delegate = self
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
                tableView.reloadData()
            case .error(let mensaje):
                indicadorCarga.stopAnimating()
                mostrarAlertaFoodLink(mensaje: mensaje)
            case .inactivo:
                break
            }
        }

        viewModel.alMostrarMensaje = { [weak self] mensaje in
            if mensaje.hasPrefix("Solicitud aceptada") {
                AnalyticsFoodLink.registrarSolicitudAceptada()
            } else if mensaje.hasPrefix("Solicitud rechazada") {
                AnalyticsFoodLink.registrarSolicitudRechazada()
            }
            self?.mostrarAlertaFoodLink(mensaje: mensaje)
        }
    }

    private func aceptar(_ item: SolicitudDonacion) {
        Task { await viewModel.aceptar(id: item.id) }
    }

    private func rechazar(_ item: SolicitudDonacion) {
        let alerta = UIAlertController(
            title: "Rechazar solicitud",
            message: "Puedes indicar un motivo.",
            preferredStyle: .alert
        )
        alerta.addTextField { $0.placeholder = "Motivo (opcional)" }
        alerta.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        alerta.addAction(UIAlertAction(title: "Rechazar", style: .destructive) { [weak self] _ in
            guard let self else { return }
            Task {
                await self.viewModel.rechazar(
                    id: item.id,
                    motivo: alerta.textFields?.first?.text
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
        content.secondaryText = "\(item.publicacionTitulo) · \(item.cantidadSolicitada.formatted()) \(item.unidad) · \(item.estado.rawValue)"
        cell.contentConfiguration = content
        return cell
    }

    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {
        let item = items[indexPath.row]
        guard item.estado == .pendiente else { return nil }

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
}
