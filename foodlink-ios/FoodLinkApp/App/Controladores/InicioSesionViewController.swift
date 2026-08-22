import UIKit
import FoodLinkCore


final class InicioSesionViewController: UIViewController {

    private var viewModel: InicioSesionViewModel?
    private var alIniciarSesion: ((SesionUsuario) -> Void)?
    private let selectorRol = UISegmentedControl(items: ["Donante", "Receptor"])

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

           aplicarFondoFoodLink()
           eliminarEspaciadorVacio()

           if let stack = txtIdentificador.superview as? UIStackView {
               stack.spacing = 13
               stack.isLayoutMarginsRelativeArrangement = true
               stack.directionalLayoutMargins = NSDirectionalEdgeInsets(
                   top: 22, leading: 20, bottom: 22, trailing: 20
               )
               EstiloFoodLink.aplicarCard(stack)
               if let icono = stack.arrangedSubviews.compactMap({ $0 as? UIImageView }).first {
                   icono.image = UIImage(systemName: "leaf.fill")
                   icono.tintColor = EstiloFoodLink.verde
               }
               let etiquetas = stack.arrangedSubviews.compactMap { $0 as? UILabel }
               etiquetas.first?.textColor = EstiloFoodLink.verdeOscuro
               etiquetas.first?.font = .preferredFont(forTextStyle: .largeTitle)
               etiquetas.dropFirst().prefix(2).forEach { $0.textColor = .secondaryLabel }

               selectorRol.selectedSegmentIndex = 0
               selectorRol.accessibilityLabel = "Tipo de usuario"
               EstiloFoodLink.aplicarSegmentos(selectorRol)
               if let etiquetaUsuario = etiquetas.first(where: { $0.text == "Usuario o correo" }),
                  let indice = stack.arrangedSubviews.firstIndex(of: etiquetaUsuario) {
                   stack.insertArrangedSubview(selectorRol, at: indice)
                   selectorRol.heightAnchor.constraint(equalToConstant: 38).isActive = true
               }
           }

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
