import UIKit
import FoodLinkCore


final class InicioSesionViewController: UIViewController {

    private lazy var viewModel =
          AppDependencies.container.crearInicioSesionViewModel()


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

           txtIdentificador.autocapitalizationType = .none
           txtIdentificador.autocorrectionType = .no

           txtContrasena.isSecureTextEntry = true
           txtContrasena.autocorrectionType = .no

           indicadorCarga.hidesWhenStopped = true
           indicadorCarga.stopAnimating()
       }

       private func configurarBindings() {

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

               self.navegarSegunRol(sesion)
           }
       }

       @IBAction func iniciarSesionTocado(_ sender: UIButton) {

           view.endEditing(true)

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

       private func navegarSegunRol(
           _ sesion: SesionUsuario
       ) {

           switch sesion.usuario.rol {

           case .donante:
               cambiarRaiz(
                   storyboardID: "donanteTabBar"
               )

           case .receptor:
               cambiarRaiz(
                   storyboardID: "receptorTabBar"
               )

           case .administrador:
               mostrarAlertaFoodLink(
                   titulo: "FoodLink",
                   mensaje:
                       "El rol administrador no está disponible en esta aplicación."
               )
           }
       }

       private func cambiarRaiz(
           storyboardID: String
       ) {

           let storyboard = UIStoryboard(
               name: "Main",
               bundle: nil
           )

           let destino =
               storyboard.instantiateViewController(
                   withIdentifier: storyboardID
               )

           guard let window = view.window else {
               return
           }

           UIView.transition(
               with: window,
               duration: 0.25,
               options: .transitionCrossDissolve,
               animations: {

                   window.rootViewController = destino

               }
           )
       }
    
}
