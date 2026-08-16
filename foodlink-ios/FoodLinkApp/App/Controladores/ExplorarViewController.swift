import UIKit
import FoodLinkCore

final class ExplorarViewController: UIViewController {

    // MARK: - Storyboard Outlets

    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var indicadorCarga: UIActivityIndicatorView!

    // MARK: - Dependencias

    private lazy var viewModel =
        AppDependencies.container.crearExplorarViewModel()

    // MARK: - Datos

    private var items: [PublicacionAlimento] = []

    // MARK: - Ciclo de vida

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Explorar alimentos"

        tableView.dataSource = self
        tableView.delegate = self

        searchBar.delegate = self

        indicadorCarga.hidesWhenStopped = true

        configurarBindings()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        Task {
            await viewModel.cargar()
        }
    }

    // MARK: - Bindings

    private func actualizarEstadoVacio() {
        guard items.isEmpty else {
            tableView.backgroundView = nil
            return
        }

        let mensaje = UILabel()
        mensaje.text = "No hay alimentos disponibles por el momento."
        mensaje.textColor = .secondaryLabel
        mensaje.textAlignment = .center
        mensaje.numberOfLines = 0
        mensaje.font = .preferredFont(forTextStyle: .body)
        tableView.backgroundView = mensaje
    }

    private func configurarBindings() {

        viewModel.alCambiarEstado = { [weak self] estado in

            guard let self else {
                return
            }

            switch estado {

            case .cargando:

                indicadorCarga.startAnimating()

            case .exito(let publicaciones):

                indicadorCarga.stopAnimating()

                items = publicaciones
                actualizarEstadoVacio()

                print("📱 EXPLORAR RECIBIÓ \(publicaciones.count) PUBLICACIONES")

                publicaciones.forEach {
                    print("• \($0.titulo) - \($0.id)")
                }


                tableView.reloadData()

            case .error(let mensaje):

                indicadorCarga.stopAnimating()

                items = []
                actualizarEstadoVacio()

                mostrarAlertaFoodLink(
                    mensaje: mensaje
                )

            case .inactivo:

                indicadorCarga.stopAnimating()
            }
        }
    }

    // MARK: - Navegación

    override func prepare(
        for segue: UIStoryboardSegue,
        sender: Any?
    ) {

        guard
            segue.identifier ==
                SegueID.mostrarDetalleAlimento,
            let publicacion =
                sender as? PublicacionAlimento
        else {
            return
        }

        print("➡️ Abriendo detalle")
        print("Título: \(publicacion.titulo)")
        print("ID: \(publicacion.id)")

        if let destino =
            segue.destination
                as? DetalleAlimentoViewController {

            destino.publicacionID =
                publicacion.id

            return
        }

        if
            let navigationController =
                segue.destination
                    as? UINavigationController,
            let destino =
                navigationController.topViewController
                    as? DetalleAlimentoViewController {

            destino.publicacionID =
                publicacion.id
        }
    }
}

// MARK: - UITableView

extension ExplorarViewController:
    UITableViewDataSource,
    UITableViewDelegate {

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {

        items.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let cell =
            tableView.dequeueReusableCell(
                withIdentifier: CellID.alimento,
                for: indexPath
            )

        let item =
            items[indexPath.row]

        var content =
            cell.defaultContentConfiguration()

        content.text =
            item.titulo

        content.secondaryText =
            "\(item.donanteNombre) · " +
            "\(item.cantidadDisponible.formatted()) " +
            "\(item.unidad) · " +
            "\(item.distrito)"

        cell.contentConfiguration =
            content

        cell.accessoryType =
            .disclosureIndicator

        return cell
    }

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {

        tableView.deselectRow(
            at: indexPath,
            animated: true
        )

        guard
            items.indices.contains(indexPath.row)
        else {
            return
        }

        let publicacion =
            items[indexPath.row]

        print("👆 Producto seleccionado:")
        print(publicacion.titulo)
        print(publicacion.id)

        performSegue(
            withIdentifier:
                SegueID.mostrarDetalleAlimento,
            sender:
                publicacion
        )
    }
}

// MARK: - UISearchBar

extension ExplorarViewController:
    UISearchBarDelegate {

    func searchBarSearchButtonClicked(
        _ searchBar: UISearchBar
    ) {

        searchBar.resignFirstResponder()

        Task {
            await viewModel.buscar(
                texto:
                    searchBar.text ?? ""
            )
        }
    }

    func searchBar(
        _ searchBar: UISearchBar,
        textDidChange searchText: String
    ) {

        if searchText.isEmpty {

            Task {
                await viewModel.buscar(
                    texto: ""
                )
            }
        }
    }
}
