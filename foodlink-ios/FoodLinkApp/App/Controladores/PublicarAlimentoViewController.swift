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
    private let scrollFormulario = UIScrollView()
    private let contenedorCTA = UIView()
    private var constraintInferiorCTA: NSLayoutConstraint?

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
          configurarTeclado()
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
          dateVencimiento.tintColor = EstiloFoodLink.verde
          txtDescripcion.textContainerInset = UIEdgeInsets(top: 12, left: 10, bottom: 12, right: 10)

          if let stack = txtTitulo.superview as? UIStackView {
              configurarSecciones(en: stack)
              configurarLayoutScrollable(con: stack)
          }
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
          stack.insertArrangedSubview(botonImagen, at: 0)
          botonImagen.heightAnchor.constraint(equalToConstant: 128).isActive = true

          txtDescripcion.constraints
              .filter { $0.firstAttribute == .height && $0.relation == .equal }
              .forEach { $0.constant = 74 }
      }

      private func configurarSecciones(en stack: UIStackView) {
          let etiquetaFecha = stack.arrangedSubviews
              .compactMap { $0 as? UILabel }
              .first { $0.text == "Fecha de vencimiento" }

          let vistasFormulario: [UIView] = [
              botonImagen, txtTitulo, txtCategoria, txtUnidad, txtCantidad,
              dateVencimiento, txtDescripcion, txtDireccion, txtDistrito
          ] + (etiquetaFecha.map { [$0] } ?? [])

          vistasFormulario.forEach {
              if stack.arrangedSubviews.contains($0) {
                  stack.removeArrangedSubview($0)
                  $0.removeFromSuperview()
              }
          }

          let introduccion = UILabel()
          introduccion.text = "Comparte alimentos con tu comunidad"
          introduccion.font = .preferredFont(forTextStyle: .title3)
          introduccion.textColor = EstiloFoodLink.verdeOscuro
          introduccion.numberOfLines = 0

          let imagenTitulo = crearTituloSeccion("Imagen principal", simbolo: "photo.fill")
          let imagenBloque = UIStackView(arrangedSubviews: [imagenTitulo, botonImagen])
          imagenBloque.axis = .vertical
          imagenBloque.spacing = 10

          let datos = crearCardSeccion(
              titulo: "Datos del alimento",
              simbolo: "leaf.fill",
              vistas: [txtTitulo, txtCategoria, txtUnidad]
          )
          let disponibilidad = crearCardSeccion(
              titulo: "Disponibilidad",
              simbolo: "calendar",
              vistas: [txtCantidad] + (etiquetaFecha.map { [$0] } ?? []) + [dateVencimiento]
          )
          let recojo = crearCardSeccion(
              titulo: "Descripción y recojo",
              simbolo: "mappin.and.ellipse",
              vistas: [txtDescripcion, txtDireccion, txtDistrito]
          )

          stack.axis = .vertical
          stack.spacing = 18
          [introduccion, imagenBloque, datos, disponibilidad, recojo].forEach(stack.addArrangedSubview)
      }

      private func crearCardSeccion(
          titulo: String,
          simbolo: String,
          vistas: [UIView]
      ) -> UIStackView {
          let seccion = UIStackView(arrangedSubviews: [crearTituloSeccion(titulo, simbolo: simbolo)] + vistas)
          seccion.axis = .vertical
          seccion.spacing = 11
          seccion.isLayoutMarginsRelativeArrangement = true
          seccion.directionalLayoutMargins = NSDirectionalEdgeInsets(
              top: 16, leading: 16, bottom: 16, trailing: 16
          )
          EstiloFoodLink.aplicarCard(seccion)
          return seccion
      }

      private func crearTituloSeccion(_ texto: String, simbolo: String) -> UILabel {
          let etiqueta = UILabel()
          let adjunto = NSTextAttachment()
          adjunto.image = UIImage(systemName: simbolo)?.withTintColor(
              EstiloFoodLink.verde,
              renderingMode: .alwaysOriginal
          )
          let contenido = NSMutableAttributedString(attachment: adjunto)
          contenido.append(NSAttributedString(string: "  \(texto)"))
          etiqueta.attributedText = contenido
          etiqueta.font = .preferredFont(forTextStyle: .headline)
          etiqueta.textColor = .label
          return etiqueta
      }

      private func configurarLayoutScrollable(con stack: UIStackView) {
          stack.removeArrangedSubview(btnPublicar)
          btnPublicar.removeFromSuperview()

          view.constraints
              .filter { constraint in
                  (constraint.firstItem as? UIView) === stack ||
                  (constraint.secondItem as? UIView) === stack
              }
              .forEach { $0.isActive = false }
          stack.removeFromSuperview()

          scrollFormulario.translatesAutoresizingMaskIntoConstraints = false
          scrollFormulario.alwaysBounceVertical = true
          scrollFormulario.keyboardDismissMode = .interactive
          scrollFormulario.contentInsetAdjustmentBehavior = .always
          stack.translatesAutoresizingMaskIntoConstraints = false

          contenedorCTA.translatesAutoresizingMaskIntoConstraints = false
          contenedorCTA.backgroundColor = EstiloFoodLink.fondo.withAlphaComponent(0.97)
          btnPublicar.translatesAutoresizingMaskIntoConstraints = false
          btnPublicar.constraints
              .filter { $0.firstAttribute == .height && $0.relation == .equal }
              .forEach { $0.constant = 54 }

          view.insertSubview(scrollFormulario, belowSubview: indicadorCarga)
          scrollFormulario.addSubview(stack)
          view.insertSubview(contenedorCTA, belowSubview: indicadorCarga)
          contenedorCTA.addSubview(btnPublicar)

          let inferior = contenedorCTA.bottomAnchor.constraint(
              equalTo: view.safeAreaLayoutGuide.bottomAnchor
          )
          constraintInferiorCTA = inferior
          NSLayoutConstraint.activate([
              scrollFormulario.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
              scrollFormulario.leadingAnchor.constraint(equalTo: view.leadingAnchor),
              scrollFormulario.trailingAnchor.constraint(equalTo: view.trailingAnchor),
              scrollFormulario.bottomAnchor.constraint(equalTo: contenedorCTA.topAnchor),

              stack.topAnchor.constraint(equalTo: scrollFormulario.contentLayoutGuide.topAnchor, constant: 16),
              stack.leadingAnchor.constraint(equalTo: scrollFormulario.frameLayoutGuide.leadingAnchor, constant: 20),
              stack.trailingAnchor.constraint(equalTo: scrollFormulario.frameLayoutGuide.trailingAnchor, constant: -20),
              stack.bottomAnchor.constraint(equalTo: scrollFormulario.contentLayoutGuide.bottomAnchor, constant: -24),

              contenedorCTA.leadingAnchor.constraint(equalTo: view.leadingAnchor),
              contenedorCTA.trailingAnchor.constraint(equalTo: view.trailingAnchor),
              inferior,
              btnPublicar.topAnchor.constraint(equalTo: contenedorCTA.topAnchor, constant: 12),
              btnPublicar.leadingAnchor.constraint(equalTo: contenedorCTA.leadingAnchor, constant: 20),
              btnPublicar.trailingAnchor.constraint(equalTo: contenedorCTA.trailingAnchor, constant: -20),
              btnPublicar.bottomAnchor.constraint(equalTo: contenedorCTA.bottomAnchor, constant: -12)
          ])
      }

      private func configurarTeclado() {
          NotificationCenter.default.addObserver(
              self,
              selector: #selector(tecladoCambio(_:)),
              name: UIResponder.keyboardWillChangeFrameNotification,
              object: nil
          )
          NotificationCenter.default.addObserver(
              self,
              selector: #selector(tecladoCambio(_:)),
              name: UIResponder.keyboardWillHideNotification,
              object: nil
          )
      }

      @objc private func tecladoCambio(_ notificacion: Notification) {
          guard let marco = notificacion.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
                let duracion = notificacion.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double else {
              return
          }
          let marcoLocal = view.convert(marco, from: nil)
          let superposicion = max(0, view.bounds.maxY - marcoLocal.minY)
          let ajuste = max(0, superposicion - view.safeAreaInsets.bottom)
          constraintInferiorCTA?.constant = -ajuste
          UIView.animate(withDuration: duracion) { self.view.layoutIfNeeded() }
      }

      deinit {
          NotificationCenter.default.removeObserver(self)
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
