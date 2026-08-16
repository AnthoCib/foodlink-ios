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
        configurarBotonCerrarSesion()
        cargarSaludo()
        configurarBindings()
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
        lblSaludo.text = nombre.isEmpty ? "¡Hola!" : "¡Hola, \(nombre)!"
    }

    private func configurarBindings() {
        viewModel.alCambiarEstado = { [weak self] estado in
            guard let self else { return }
            switch estado {
            case .exito(let data):
                lblPublicaciones.text = "\(data.donacionesRecientes.count)"
                lblSolicitudesPendientes.text = "\(data.solicitudesPendientes)"
            case .error(let mensaje):
                mostrarAlertaFoodLink(mensaje: mensaje)
            case .inactivo, .cargando:
                break
            }
        }
    }
}
