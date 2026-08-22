import UIKit
import FoodLinkCore

final class DetalleAlimentoViewController: UIViewController {
    var publicacionID: UUID!

    private let imagenPrincipal = UIImageView()

   
    @IBOutlet weak var lblTitulo: UILabel!
    @IBOutlet weak var lblDonante: UILabel!
    @IBOutlet weak var lblCantidad: UILabel!
    @IBOutlet weak var lblVencimiento: UILabel!
    @IBOutlet weak var lblDistrito: UILabel!
    @IBOutlet weak var lblDescripcion: UILabel!
    
    @IBOutlet weak var indicadorCarga: UIActivityIndicatorView!
    
    private var viewModel: DetalleAlimentoViewModel!
    private var publicacion: PublicacionAlimento?

    // MARK: - Lifecycle

       override func viewDidLoad() {
           super.viewDidLoad()

           aplicarFondoFoodLink()
           configurarEstilo()

           indicadorCarga.hidesWhenStopped = true
           indicadorCarga.stopAnimating()

           guard let publicacionID else {
               mostrarAlertaFoodLink(
                   mensaje: "No se recibió la publicación seleccionada."
               )
               return
           }

           let nuevoViewModel =
               AppDependencies.container
                   .crearDetalleAlimentoViewModel(
                       id: publicacionID
                   )

           viewModel = nuevoViewModel

           configurarBindings(
               viewModel: nuevoViewModel
           )

           Task {
               await nuevoViewModel.cargar()
           }
       }

       private func configurarEstilo() {
           guard let stack = lblTitulo.superview as? UIStackView else { return }

           imagenPrincipal.translatesAutoresizingMaskIntoConstraints = false
           imagenPrincipal.contentMode = .scaleAspectFill
           imagenPrincipal.clipsToBounds = true
           imagenPrincipal.layer.cornerRadius = 18
           imagenPrincipal.layer.cornerCurve = .continuous
           imagenPrincipal.backgroundColor = EstiloFoodLink.verdeSuave
           stack.insertArrangedSubview(imagenPrincipal, at: 0)
           imagenPrincipal.heightAnchor.constraint(equalToConstant: 210).isActive = true

           lblTitulo.font = .preferredFont(forTextStyle: .title1)
           lblTitulo.textColor = .label
           lblTitulo.numberOfLines = 0
           lblDonante.textColor = EstiloFoodLink.verde
           lblDonante.font = .preferredFont(forTextStyle: .headline)
           lblCantidad.font = .preferredFont(forTextStyle: .title3)
           lblCantidad.textColor = EstiloFoodLink.verdeOscuro
           lblVencimiento.textColor = .secondaryLabel
           lblDistrito.textColor = .secondaryLabel
           lblDescripcion.font = .preferredFont(forTextStyle: .body)
           lblDescripcion.numberOfLines = 0
           stack.spacing = 12
           configurarBloquesInformacion(en: stack)
           stack.arrangedSubviews
               .compactMap { $0 as? UIButton }
               .forEach(EstiloFoodLink.aplicarBotonPrimario)
       }

       private func configurarBloquesInformacion(en stack: UIStackView) {
           guard let indice = stack.arrangedSubviews.firstIndex(of: lblCantidad) else { return }
           [lblCantidad, lblVencimiento, lblDistrito].forEach {
               stack.removeArrangedSubview($0)
               $0.removeFromSuperview()
           }
           let resumen = UIStackView(arrangedSubviews: [lblCantidad, lblVencimiento, lblDistrito])
           resumen.axis = .vertical
           resumen.spacing = 9
           resumen.isLayoutMarginsRelativeArrangement = true
           resumen.directionalLayoutMargins = NSDirectionalEdgeInsets(
               top: 16, leading: 16, bottom: 16, trailing: 16
           )
           EstiloFoodLink.aplicarCard(resumen)
           stack.insertArrangedSubview(resumen, at: indice)

           let tituloDescripcion = UILabel()
           tituloDescripcion.text = "Descripción"
           tituloDescripcion.font = .preferredFont(forTextStyle: .headline)
           if let indiceDescripcion = stack.arrangedSubviews.firstIndex(of: lblDescripcion) {
               stack.insertArrangedSubview(tituloDescripcion, at: indiceDescripcion)
           }
       }

       // MARK: - Bindings

       private func configurarBindings(
           viewModel: DetalleAlimentoViewModel
       ) {

           viewModel.alCambiarEstado = { [weak self] estado in

               guard let self else {
                   return
               }

               switch estado {

               case .cargando:

                   indicadorCarga.startAnimating()

               case .exito(let item):

                   indicadorCarga.stopAnimating()

                   publicacion = item

                   mostrarDetalle(
                       item
                   )

               case .error(let mensaje):

                   indicadorCarga.stopAnimating()

                   mostrarAlertaFoodLink(
                       mensaje: mensaje
                   )

               case .inactivo:

                   indicadorCarga.stopAnimating()
               }
           }
       }

       // MARK: - Mostrar datos

       private func mostrarDetalle(
           _ item: PublicacionAlimento
       ) {

           lblTitulo.text =
               item.titulo

           imagenPrincipal.image =
               EstiloFoodLink.imagenPrincipal(de: item)
           imagenPrincipal.accessibilityLabel =
               "Imagen de \(item.titulo)"

           lblDonante.text =
               "Donado por \(item.donanteNombre)"

           lblCantidad.text =
               "Disponible: " +
               "\(item.cantidadDisponible.formatted()) " +
               item.unidad

           lblVencimiento.text =
               "Vence: " +
               item.fechaVencimiento.formatted(
                   date: .abbreviated,
                   time: .shortened
               )

           lblDistrito.text =
               [
                   item.categoria.nombre,
                   item.distrito,
                   ""
               ]
               .filter { !$0.isEmpty }
               .joined(separator: " · ")

           lblDescripcion.text =
               item.descripcion

       }

       // MARK: - Solicitar donación

       @IBAction
       func solicitarTocado(
           _ sender: UIButton
       ) {

           guard let publicacion else {
               mostrarAlertaFoodLink(
                   mensaje: "Todavía no se ha cargado el alimento."
               )
               return
           }

           performSegue(
               withIdentifier:
                   SegueID.mostrarSolicitarDonacion,
               sender:
                   publicacion
           )
       }

       // MARK: - Navegación

       override func prepare(
           for segue: UIStoryboardSegue,
           sender: Any?
       ) {

           guard
               segue.identifier ==
                   SegueID.mostrarSolicitarDonacion,
               let publicacion =
                   sender as? PublicacionAlimento
           else {
               return
           }

           if let destino =
               segue.destination
                   as? SolicitarDonacionViewController {

               destino.publicacion =
                   publicacion

               return
           }

           if
               let nav =
                   segue.destination
                       as? UINavigationController,
               let destino =
                   nav.topViewController
                       as? SolicitarDonacionViewController {

               destino.publicacion =
                   publicacion
           }
       }
}
