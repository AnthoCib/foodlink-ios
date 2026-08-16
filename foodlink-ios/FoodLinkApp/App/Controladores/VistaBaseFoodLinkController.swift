import UIKit
import FoodLinkCore

final class VistaBaseFoodLinkController: UIViewController {
    private let dependencias: ContenedorDependencias

    init(dependencias: ContenedorDependencias) {
        self.dependencias = dependencias
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("Usa init(dependencias:)")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "FoodLink"
        view.backgroundColor = .systemBackground

        let titulo = UILabel()
        titulo.text = "FoodLink base listo"
        titulo.font = .preferredFont(forTextStyle: .title1)
        titulo.textAlignment = .center

        let detalle = UILabel()
        detalle.text = "La lógica, validaciones, repositorios mock y ViewModels están disponibles en FoodLinkCore. Ahora crea las escenas en Storyboard."
        detalle.numberOfLines = 0
        detalle.textAlignment = .center

        let boton = UIButton(type: .system)
        boton.configuration = .filled()
        boton.configuration?.title = "Probar inicio receptor"
        boton.addTarget(self, action: #selector(probarInicio), for: .touchUpInside)

        let pila = UIStackView(arrangedSubviews: [titulo, detalle, boton])
        pila.axis = .vertical
        pila.spacing = 24
        pila.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(pila)

        NSLayoutConstraint.activate([
            pila.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 24),
            pila.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -24),
            pila.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    @objc private func probarInicio() {
        let viewModel = dependencias.crearInicioReceptorViewModel()
        viewModel.alCambiarEstado = { estado in
            switch estado {
            case .exito(let inicio):
                print("Publicaciones cercanas: \(inicio.publicacionesCercanas.count)")
            case .error(let mensaje):
                print(mensaje)
            default:
                break
            }
        }
        Task { await viewModel.cargar() }
    }
}
