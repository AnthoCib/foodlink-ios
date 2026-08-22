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

        aplicarFondoFoodLink()

        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(CeldaPublicacion.self, forCellReuseIdentifier: CellID.alimento)
        tableView.rowHeight = 122
        tableView.separatorStyle = .none
        tableView.backgroundColor = .clear
        tableView.contentInset = UIEdgeInsets(top: 4, left: 0, bottom: 16, right: 0)

        searchBar.delegate = self
        searchBar.searchBarStyle = .minimal
        searchBar.placeholder = "Buscar alimentos"
        searchBar.tintColor = EstiloFoodLink.verde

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

        guard let cell =
            tableView.dequeueReusableCell(
                withIdentifier: CellID.alimento,
                for: indexPath
            ) as? CeldaPublicacion else {
            return UITableViewCell()
        }

        let item =
            items[indexPath.row]

        cell.configurar(con: item)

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

        performSegue(
            withIdentifier:
                SegueID.mostrarDetalleAlimento,
            sender:
                publicacion
        )
    }
}

private final class CeldaPublicacion: UITableViewCell {
    private let tarjeta = UIView()
    private let foto = UIImageView()
    private let titulo = UILabel()
    private let detalle = UILabel()
    private let chip = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        configurarVista()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configurarVista()
    }

    private func configurarVista() {
        backgroundColor = .clear
        selectionStyle = .none
        EstiloFoodLink.aplicarCard(tarjeta)
        tarjeta.translatesAutoresizingMaskIntoConstraints = false
        tarjeta.directionalLayoutMargins = NSDirectionalEdgeInsets(
            top: 12, leading: 12, bottom: 12, trailing: 14
        )
        contentView.addSubview(tarjeta)

        foto.contentMode = .scaleAspectFill
        foto.clipsToBounds = true
        foto.layer.cornerRadius = 12
        foto.backgroundColor = EstiloFoodLink.verdeSuave
        titulo.font = .preferredFont(forTextStyle: .headline)
        titulo.textColor = .label
        titulo.numberOfLines = 2
        detalle.font = .preferredFont(forTextStyle: .subheadline)
        detalle.textColor = .secondaryLabel
        detalle.numberOfLines = 2
        chip.font = .preferredFont(forTextStyle: .caption1)
        chip.textColor = EstiloFoodLink.verde
        chip.backgroundColor = EstiloFoodLink.verdeSuave
        chip.layer.cornerRadius = 8
        chip.clipsToBounds = true
        chip.textAlignment = .center
        chip.setContentCompressionResistancePriority(.required, for: .horizontal)

        let textos = UIStackView(arrangedSubviews: [titulo, detalle, chip])
        textos.axis = .vertical
        textos.alignment = .leading
        textos.spacing = 5
        [foto, textos].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            tarjeta.addSubview($0)
        }

        NSLayoutConstraint.activate([
            tarjeta.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            tarjeta.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            tarjeta.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 7),
            tarjeta.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -7),
            foto.leadingAnchor.constraint(equalTo: tarjeta.layoutMarginsGuide.leadingAnchor),
            foto.topAnchor.constraint(equalTo: tarjeta.layoutMarginsGuide.topAnchor),
            foto.bottomAnchor.constraint(equalTo: tarjeta.layoutMarginsGuide.bottomAnchor),
            foto.widthAnchor.constraint(equalToConstant: 88),
            textos.leadingAnchor.constraint(equalTo: foto.trailingAnchor, constant: 12),
            textos.trailingAnchor.constraint(equalTo: tarjeta.layoutMarginsGuide.trailingAnchor),
            textos.centerYAnchor.constraint(equalTo: tarjeta.centerYAnchor),
            chip.heightAnchor.constraint(equalToConstant: 24),
            chip.widthAnchor.constraint(greaterThanOrEqualToConstant: 76)
        ])
    }

    func configurar(con publicacion: PublicacionAlimento) {
        foto.image = EstiloFoodLink.imagenPrincipal(de: publicacion)
        titulo.text = publicacion.titulo
        detalle.text = "\(publicacion.donanteNombre)\n\(publicacion.cantidadDisponible.formatted()) \(publicacion.unidad) · \(publicacion.distrito)"
        chip.text = "  \(publicacion.categoria.nombre)  "
        foto.accessibilityLabel = "Imagen de \(publicacion.titulo)"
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
