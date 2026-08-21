import UIKit
import FoodLinkCore


final class InicioSesionViewController: UIViewController {

    private var viewModel: InicioSesionViewModel?
    private var alIniciarSesion: ((SesionUsuario) -> Void)?

    func configurar(
        viewModel: InicioSesionViewModel,
        alIniciarSesion: @escaping (SesionUsuario) -> Void
    ) {
        self.viewModel = viewModel
        self.alIniciarSesion = alIniciarSesion
    }


    @IBOutlet weak var txtIdentificador: UITextField!
    @IBOutlet weak var txtContrasena: UITextField!
    @IBOutlet weak var btnIniciarSesion: UIButton!
    @IBOutlet weak var indicadorCarga: UIActivityIndicatorView!
    
    
    override func viewDidLoad() {
           super.viewDidLoad()

           configurarVista()
           configurarBindings()
       }

       private func configurarVista() {

           view.backgroundColor = .systemBackground
           eliminarEspaciadorVacio()

           txtIdentificador.autocapitalizationType = .none
           txtIdentificador.autocorrectionType = .no

           txtContrasena.isSecureTextEntry = true
           txtContrasena.autocorrectionType = .no

           [txtIdentificador, txtContrasena].forEach(EstiloFoodLink.aplicarCampo)
           EstiloFoodLink.aplicarBotonDashboard(btnIniciarSesion)

           indicadorCarga.hidesWhenStopped = true
           indicadorCarga.stopAnimating()
       }

       private func eliminarEspaciadorVacio() {
           guard let stack = txtIdentificador.superview as? UIStackView else { return }

           let espaciador = stack.arrangedSubviews.first { vista in
               type(of: vista) == UIView.self
                   && vista.subviews.isEmpty
                   && vista.constraints.contains {
                       $0.firstAttribute == .height && $0.constant == 12
                   }
           }

           guard let espaciador else { return }
           stack.removeArrangedSubview(espaciador)
           espaciador.removeFromSuperview()
       }

       private func configurarBindings() {

           guard let viewModel else {
               assertionFailure("InicioSesionViewController no recibió su ViewModel.")
               return
           }

           viewModel.alCambiarEstado = { [weak self] estado in

               guard let self else {
                   return
               }

               switch estado {

               case .inactivo:
                   self.detenerCarga()

               case .procesando:
                   self.iniciarCarga()

               case .completado:
                   self.detenerCarga()

               case .error(let mensaje):
                   self.detenerCarga()

                   self.mostrarAlertaFoodLink(
                       titulo: "No se pudo iniciar sesión",
                       mensaje: mensaje
                   )
               }
           }

           viewModel.alIniciarSesion = { [weak self] sesion in

               guard let self else {
                   return
               }

               self.alIniciarSesion?(sesion)
               AnalyticsFoodLink.registrarLogin(rol: sesion.usuario.rol.rawValue)
               AppDependencies.registrarLoginFirebase(sesion)
           }
       }

       @IBAction func iniciarSesionTocado(_ sender: UIButton) {

           view.endEditing(true)

           guard let viewModel else { return }

           viewModel.identificador =
               txtIdentificador.text ?? ""

           viewModel.contrasena =
               txtContrasena.text ?? ""

           Task {
               await viewModel.iniciarSesion()
           }
       }

       private func iniciarCarga() {

           btnIniciarSesion.isEnabled = false
           indicadorCarga.startAnimating()
       }

       private func detenerCarga() {

           btnIniciarSesion.isEnabled = true
           indicadorCarga.stopAnimating()
       }

}
