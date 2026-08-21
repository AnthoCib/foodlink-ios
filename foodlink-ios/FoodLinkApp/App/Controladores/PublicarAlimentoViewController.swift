import UIKit
import FoodLinkCore
import PhotosUI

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

    private let botonImagen = UIButton(type: .system)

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

      private var categorias: [CategoriaAlimento] = DatosMock.categorias

      private var unidades: [UnidadMedida] = DatosMock.unidades.enumerated().map { indice, nombre in
          UnidadMedida(id: UUID(), codigo: "MOCK_\(indice)", nombre: nombre, tipo: "CANTIDAD")
      }


      // MARK: - Ciclo de vida

      override func viewDidLoad() {
          super.viewDidLoad()

          title = "Publicar alimento"

          aplicarFondoFoodLink()

          configurarVista()
          configurarPickers()
          configurarBindings()
          seleccionarValoresIniciales()
          Task { await viewModel.cargarCatalogos() }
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

          configurarSelectorImagen()
          [txtCategoria, txtUnidad, txtTitulo, txtCantidad, txtDescripcion,
           txtDireccion, txtDistrito].forEach(EstiloFoodLink.aplicarCampo)
          EstiloFoodLink.aplicarBotonPrimario(btnPublicar)
      }

      private func configurarSelectorImagen() {
          guard let stack = txtTitulo.superview as? UIStackView else { return }

          var configuracion = UIButton.Configuration.tinted()
          configuracion.title = "Agregar imagen principal"
          configuracion.image = UIImage(systemName: "photo.badge.plus")
          configuracion.imagePlacement = .leading
          configuracion.imagePadding = 12
          configuracion.baseForegroundColor = EstiloFoodLink.verde
          configuracion.baseBackgroundColor = EstiloFoodLink.verdeSuave
          configuracion.cornerStyle = .large
          botonImagen.configuration = configuracion
          botonImagen.contentHorizontalAlignment = .leading
          botonImagen.imageView?.contentMode = .scaleAspectFill
          botonImagen.clipsToBounds = true
          botonImagen.addTarget(self, action: #selector(seleccionarImagen), for: .touchUpInside)
          stack.insertArrangedSubview(botonImagen, at: 4)
          botonImagen.heightAnchor.constraint(equalToConstant: 72).isActive = true
          stack.spacing = 8

          txtDescripcion.constraints
              .filter { $0.firstAttribute == .height && $0.relation == .equal }
              .forEach { $0.constant = 74 }
      }

      @objc
      private func seleccionarImagen() {
          var configuracion = PHPickerConfiguration(photoLibrary: .shared())
          configuracion.filter = .images
          configuracion.selectionLimit = 1
          let picker = PHPickerViewController(configuration: configuracion)
          picker.delegate = self
          present(picker, animated: true)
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
              unidades.first?.nombre

          viewModel.unidad =
              unidades.first?.nombre ?? "unidades"

          viewModel.unidadMedidaId = unidades.first?.id
      }


      // MARK: - Bindings

      private func configurarBindings() {

          viewModel.alCargarCatalogos = { [weak self] categorias, unidades in
              guard let self, !categorias.isEmpty, !unidades.isEmpty else { return }
              self.categorias = categorias
              self.unidades = unidades
              self.categoriaPicker.reloadAllComponents()
              self.unidadPicker.reloadAllComponents()
              self.seleccionarValoresIniciales()
          }

          viewModel.alPublicar = { publicacion in
              AnalyticsFoodLink.registrarPublicacionCreada(
                  categoria: publicacion.categoria.codigo,
                  unidad: publicacion.unidad
              )
              AppDependencies.registrarPublicacionFirebase(publicacion)
          }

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
              direccion

          viewModel.distrito = distrito


          // Ubicación fija MVP:
          // Ventanilla

          do {
              if viewModel.imagenes.isEmpty,
                 let datosPlaceholder = EstiloFoodLink.placeholder(
                    categoria: categorias.first { $0.id == viewModel.categoriaId }
                 ).pngData() {
                  try viewModel.agregarImagen(datosPlaceholder)
              }

              viewModel.coordenada = AppConfig.dataMode == .remote
                  ? AppConfig.coordenadaDemoRemota
                  : try Coordenada(latitud: -11.8770, longitud: -77.1280)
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
          viewModel.imagenes.removeAll()
          botonImagen.configuration?.title = "Agregar imagen principal"
          botonImagen.configuration?.image = UIImage(systemName: "photo.badge.plus")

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

          return unidades[row].nombre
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
                  unidad.nombre

              viewModel.unidad =
                  unidad.nombre

              viewModel.unidadMedidaId = unidad.id
          }
      }
}

extension PublicarAlimentoViewController: PHPickerViewControllerDelegate {
    func picker(
        _ picker: PHPickerViewController,
        didFinishPicking results: [PHPickerResult]
    ) {
        picker.dismiss(animated: true)
        guard let proveedor = results.first?.itemProvider,
              proveedor.canLoadObject(ofClass: UIImage.self) else { return }

        proveedor.loadObject(ofClass: UIImage.self) { [weak self] objeto, error in
            DispatchQueue.main.async {
                guard let self else { return }
                if let error {
                    print("No se pudo cargar la imagen seleccionada: \(error)")
                    self.mostrarAlertaFoodLink(
                        mensaje: "No se pudo cargar la imagen seleccionada. Intenta con otra."
                    )
                    return
                }
                guard let imagen = objeto as? UIImage,
                      let datos = imagen.jpegData(compressionQuality: 0.78) else {
                    self.mostrarAlertaFoodLink(mensaje: "No se pudo preparar la imagen seleccionada.")
                    return
                }

                do {
                    self.viewModel.imagenes.removeAll()
                    try self.viewModel.agregarImagen(datos)
                    var configuracion = self.botonImagen.configuration
                    configuracion?.title = "Imagen lista · Toca para cambiar"
                    configuracion?.image = imagen.preparingThumbnail(
                        of: CGSize(width: 56, height: 56)
                    ) ?? imagen
                    self.botonImagen.configuration = configuracion
                } catch {
                    self.mostrarAlertaFoodLink(mensaje: error.localizedDescription)
                }
            }
        }
    }
}
