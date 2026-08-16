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
        configurarBotonCerrarSesion()
        cargarSaludo()
        configurarBindings()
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
        lblSaludo.text = nombre.isEmpty ? "¡Hola!" : "¡Hola, \(nombre)!"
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
                lblSolicitudesActivas.text = "Solicitudes activas: \(solicitudes.count)"
            case .error:
                lblSolicitudesActivas.text = "Solicitudes activas: 0"
            case .inactivo, .cargando:
                break
            }
        }
    }
}
