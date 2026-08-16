import UIKit
import FoodLinkCore

final class PublicarAlimentoViewController: UIViewController {

    @IBOutlet weak var txtCategoria: UITextField!
    @IBOutlet weak var txtUnidad: UITextField!
    @IBOutlet weak var txtTitulo: UITextField!
    @IBOutlet weak var txtCantidad: UITextField!
    @IBOutlet weak var dateVencimiento: UIDatePicker!
    @IBOutlet weak var txtDescripcion: UITextView!
    @IBOutlet weak var txtDireccion: UITextField!
    @IBOutlet weak var txtDistrito: UITextField!
    @IBOutlet weak var btnPublicar: UIButton!
    @IBOutlet weak var indicadorCarga: UIActivityIndicatorView!

    // MARK: - ViewModel

      private lazy var viewModel =
          AppDependencies.container
              .crearPublicarAlimentoViewModel()


      // MARK: - Pickers

      private let categoriaPicker =
          UIPickerView()

      private let unidadPicker =
          UIPickerView()


      // MARK: - Datos temporales MVP

      private struct CategoriaMVP {
          let nombre: String
          let id: UUID
      }

      private let categorias: [CategoriaMVP] = [

          CategoriaMVP(
              nombre: "Panadería",
              id: UUID(
                  uuidString:
                      "10000000-0000-0000-0000-000000000001"
              )!
          ),

          CategoriaMVP(
              nombre: "Frutas y verduras",
              id: UUID(
                  uuidString:
                      "10000000-0000-0000-0000-000000000002"
              )!
          ),

          CategoriaMVP(
              nombre: "Alimentos preparados",
              id: UUID(
                  uuidString:
                      "10000000-0000-0000-0000-000000000003"
              )!
          ),

          CategoriaMVP(
              nombre: "Lácteos",
              id: UUID(
                  uuidString:
                      "10000000-0000-0000-0000-000000000004"
              )!
          ),

          CategoriaMVP(
              nombre: "Carnes",
              id: UUID(
                  uuidString:
                      "10000000-0000-0000-0000-000000000005"
              )!
          ),

          CategoriaMVP(
              nombre: "Cereales y menestras",
              id: UUID(
                  uuidString:
                      "10000000-0000-0000-0000-000000000006"
              )!
          ),

          CategoriaMVP(
              nombre: "Bebidas",
              id: UUID(
                  uuidString:
                      "10000000-0000-0000-0000-000000000007"
              )!
          ),

          CategoriaMVP(
              nombre: "Otros",
              id: UUID(
                  uuidString:
                      "10000000-0000-0000-0000-000000000008"
              )!
          )
      ]

      private let unidades = [
          "unidades",
          "kg",
          "gramos",
          "litros",
          "porciones",
          "cajas",
          "paquetes"
      ]


      // MARK: - Ciclo de vida

      override func viewDidLoad() {
          super.viewDidLoad()

          title = "Publicar alimento"

          configurarVista()
          configurarPickers()
          configurarBindings()
          seleccionarValoresIniciales()
      }


      // MARK: - Configuración

      private func configurarVista() {

          txtCantidad.keyboardType = .decimalPad

          txtDistrito.text = "Ventanilla"

          txtDistrito.isUserInteractionEnabled = false

          dateVencimiento.minimumDate =
              Date().addingTimeInterval(60)

          dateVencimiento.date =
              Date().addingTimeInterval(86400)

          indicadorCarga.hidesWhenStopped = true
          indicadorCarga.stopAnimating()
      }


      private func configurarPickers() {

          categoriaPicker.dataSource = self
          categoriaPicker.delegate = self

          unidadPicker.dataSource = self
          unidadPicker.delegate = self

          categoriaPicker.tag = 1
          unidadPicker.tag = 2

          txtCategoria.inputView =
              categoriaPicker

          txtUnidad.inputView =
              unidadPicker

          txtCategoria.inputAccessoryView =
              crearToolbar()

          txtUnidad.inputAccessoryView =
              crearToolbar()
      }


      private func crearToolbar() -> UIToolbar {

          let toolbar = UIToolbar()

          toolbar.sizeToFit()

          let flexible =
              UIBarButtonItem(
                  barButtonSystemItem: .flexibleSpace,
                  target: nil,
                  action: nil
              )

          let listo =
              UIBarButtonItem(
                  barButtonSystemItem: .done,
                  target: self,
                  action: #selector(cerrarPicker)
              )

          toolbar.items = [
              flexible,
              listo
          ]

          return toolbar
      }


      @objc
      private func cerrarPicker() {
          view.endEditing(true)
      }


      private func seleccionarValoresIniciales() {

          guard
              let primeraCategoria =
                  categorias.first
          else {
              return
          }

          txtCategoria.text =
              primeraCategoria.nombre

          viewModel.categoriaId =
              primeraCategoria.id

          txtUnidad.text =
              unidades.first

          viewModel.unidad =
              unidades.first ?? "unidades"
      }


      // MARK: - Bindings

      private func configurarBindings() {

          viewModel.alCambiarEstado = {
              [weak self] estado in

              guard let self else {
                  return
              }

              switch estado {

              case .procesando:

                  btnPublicar.isEnabled = false

                  indicadorCarga
                      .startAnimating()


              case .completado(let mensaje):

                  btnPublicar.isEnabled = true

                  indicadorCarga
                      .stopAnimating()

                  mostrarConfirmacion(
                      mensaje: mensaje
                  )


              case .error(let mensaje):

                  btnPublicar.isEnabled = true

                  indicadorCarga
                      .stopAnimating()

                  mostrarAlertaFoodLink(
                      mensaje: mensaje
                  )


              case .inactivo:

                  indicadorCarga
                      .stopAnimating()
              }
          }
      }


      // MARK: - Publicar

      @IBAction
      func publicarTocado(
          _ sender: UIButton
      ) {

          view.endEditing(true)

          // Datos del formulario

          viewModel.titulo =
              txtTitulo.text ?? ""

          viewModel.descripcion =
              txtDescripcion.text ?? ""

          viewModel.cantidadTexto =
              txtCantidad.text ?? ""

          viewModel.fechaVencimiento =
              dateVencimiento.date

          // Para el MVP:
          // recojo una hora después

          viewModel.fechaRecojo =
              Date().addingTimeInterval(3600)


          // Dirección + distrito

          let direccion =
              txtDireccion.text?
                  .trimmingCharacters(
                      in: .whitespacesAndNewlines
                  ) ?? ""

          let distrito =
              txtDistrito.text?
                  .trimmingCharacters(
                      in: .whitespacesAndNewlines
                  ) ?? "Ventanilla"

          viewModel.direccion =
              "\(direccion), \(distrito)"


          // Ubicación fija MVP:
          // Ventanilla

          do {
              viewModel.coordenada = try Coordenada(
                  latitud: -11.8770,
                  longitud: -77.1280
              )
          } catch {
              mostrarAlertaFoodLink(
                  mensaje: "No se pudo establecer la ubicación de recojo."
              )
              return
          }


          // Publicar

          Task {
              await viewModel.publicar()
          }
      }


      // MARK: - Confirmación

      private func mostrarConfirmacion(
          mensaje: String
      ) {

          let alerta =
              UIAlertController(
                  title: "FoodLink",
                  message: mensaje,
                  preferredStyle: .alert
              )

          alerta.addAction(
              UIAlertAction(
                  title: "Aceptar",
                  style: .default
              ) { [weak self] _ in

                  guard let self else {
                      return
                  }

                  limpiarFormulario()

                  // Volver al HOME Donante

                  tabBarController?
                      .selectedIndex = 0
              }
          )

          present(
              alerta,
              animated: true
          )
      }


      // MARK: - Limpiar

      private func limpiarFormulario() {

          txtTitulo.text = ""
          txtCantidad.text = ""
          txtDescripcion.text = ""
          txtDireccion.text = ""

          dateVencimiento.date =
              Date().addingTimeInterval(86400)

          seleccionarValoresIniciales()
      }
  }


  // MARK: - UIPickerView

  extension PublicarAlimentoViewController:
      UIPickerViewDataSource,
      UIPickerViewDelegate {

      func numberOfComponents(
          in pickerView: UIPickerView
      ) -> Int {
          1
      }


      func pickerView(
          _ pickerView: UIPickerView,
          numberOfRowsInComponent component: Int
      ) -> Int {

          if pickerView.tag == 1 {
              return categorias.count
          }

          return unidades.count
      }


      func pickerView(
          _ pickerView: UIPickerView,
          titleForRow row: Int,
          forComponent component: Int
      ) -> String? {

          if pickerView.tag == 1 {
              return categorias[row].nombre
          }

          return unidades[row]
      }


      func pickerView(
          _ pickerView: UIPickerView,
          didSelectRow row: Int,
          inComponent component: Int
      ) {

          if pickerView.tag == 1 {

              let categoria =
                  categorias[row]

              txtCategoria.text =
                  categoria.nombre

              viewModel.categoriaId =
                  categoria.id

          } else {

              let unidad =
                  unidades[row]

              txtUnidad.text =
                  unidad

              viewModel.unidad =
                  unidad
          }
      }
}

