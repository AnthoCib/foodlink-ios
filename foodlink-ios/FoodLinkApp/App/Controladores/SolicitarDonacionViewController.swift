import UIKit
import FoodLinkCore

final class SolicitarDonacionViewController: UIViewController {
    
    var publicacion: PublicacionAlimento!

    // STORYBOARD OUTLETS

    @IBOutlet weak var lblAlimento: UILabel!
    @IBOutlet weak var lblDisponible: UILabel!
    @IBOutlet weak var txtBeneficiarios: UITextField!
    @IBOutlet weak var txtCantidad: UITextField!
    @IBOutlet weak var dateRecojo: UIDatePicker!
    @IBOutlet weak var btnEnviar: UIButton!
    @IBOutlet weak var txtNotas: UITextView!
    @IBOutlet weak var indicadorCarga: UIActivityIndicatorView!
    
    private var viewModel: SolicitarDonacionViewModel!

    override func viewDidLoad() {
          super.viewDidLoad()

          title = "Solicitar donación"

          guard let publicacion else {
              mostrarAlertaFoodLink(
                  mensaje:
                      "No se recibió el alimento seleccionado."
              )
              return
          }

          configurarVista(
              publicacion: publicacion
          )

          viewModel =
              AppDependencies.container
                  .crearSolicitarDonacionViewModel(
                      publicacion: publicacion
                  )

          configurarBindings()
      }

      private func configurarVista(
          publicacion: PublicacionAlimento
      ) {

          lblAlimento.text =
              publicacion.titulo

          lblDisponible.text =
              "Disponible: " +
              "\(publicacion.cantidadDisponible.formatted()) " +
              publicacion.unidad

          txtCantidad.keyboardType =
              .decimalPad

          txtBeneficiarios.keyboardType =
              .numberPad

          dateRecojo.minimumDate =
              Date().addingTimeInterval(60)

          dateRecojo.date =
              Date().addingTimeInterval(3600)

          indicadorCarga.hidesWhenStopped =
              true

          indicadorCarga.stopAnimating()
      }

      // MARK: - Acción

      @IBAction
      func enviarTocado(
          _ sender: UIButton
      ) {

          view.endEditing(true)

          guard let viewModel else { return }
          viewModel.cantidadTexto = txtCantidad.text ?? ""
          viewModel.beneficiariosTexto = txtBeneficiarios.text ?? ""
          viewModel.fechaRecojo = dateRecojo.date
          viewModel.mensaje = txtNotas.text ?? ""

          Task {
              await viewModel.enviar()
          }
      }

 
    private func configurarBindings() {
        viewModel.alCrearSolicitud = { solicitud in
            AnalyticsFoodLink.registrarSolicitudCreada(
                cantidad: solicitud.cantidadSolicitada,
                unidad: solicitud.unidad
            )
            AppDependencies.registrarSolicitudFirebase(solicitud)
        }

        viewModel.alCambiarEstado = { [weak self] estado in
            guard let self else { return }
            switch estado {
            case .procesando:
                btnEnviar.isEnabled = false
                indicadorCarga.startAnimating()
            case .completado(let mensaje):
                btnEnviar.isEnabled = true
                indicadorCarga.stopAnimating()
                mostrarAlertaFoodLink(mensaje: mensaje) { [weak self] in
                    guard let self else { return }
                    tabBarController?.selectedIndex = 2
                    navigationController?.popToRootViewController(animated: false)
                }
            case .error(let mensaje):
                btnEnviar.isEnabled = true
                indicadorCarga.stopAnimating()
                mostrarAlertaFoodLink(mensaje: mensaje)
            case .inactivo:
                break
            }
        }
    }
}
