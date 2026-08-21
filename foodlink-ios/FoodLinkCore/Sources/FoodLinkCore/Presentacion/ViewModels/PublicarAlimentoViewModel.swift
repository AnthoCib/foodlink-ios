import Foundation

@MainActor
public final class PublicarAlimentoViewModel {

    private let casoUso: PublicarAlimentoCasoUso
    private let repositorio: any RepositorioPublicaciones
    private var publicando = false

    public var titulo = ""
    public var descripcion = ""
    public var categoriaId: UUID?
    public var cantidadTexto = ""
    public var unidad = "unidades"
    public var unidadMedidaId: UUID?
    public var distrito = "Ventanilla"

    public var fechaVencimiento =
        Date().addingTimeInterval(86400)

    public var fechaRecojo =
        Date().addingTimeInterval(3600)

    public var direccion = ""
    public var coordenada: Coordenada?
    public var imagenes: [Data] = []

    public private(set) var estado: EstadoOperacion = .inactivo {
        didSet {
            alCambiarEstado?(estado)
        }
    }

    public var alCambiarEstado:
        ((EstadoOperacion) -> Void)?

    public var alPublicar:
        ((PublicacionAlimento) -> Void)?

    public var alCargarCatalogos: (([CategoriaAlimento], [UnidadMedida]) -> Void)?

    public init(casoUso: PublicarAlimentoCasoUso, repositorio: any RepositorioPublicaciones) {
        self.casoUso = casoUso
        self.repositorio = repositorio
    }

    public func cargarCatalogos() async {
        do {
            async let categorias = repositorio.listarCategorias()
            async let unidades = repositorio.listarUnidadesMedida()
            alCargarCatalogos?(try await categorias, try await unidades)
        } catch {
            estado = .error(error.localizedDescription)
        }
    }

    // MARK: - Imágenes

    public func agregarImagen(_ datos: Data) throws {

        guard imagenes.count < 4 else {
            throw ErrorAplicacion.validacion(
                "Solo puedes agregar hasta 4 imágenes."
            )
        }

        guard datos.count <= 5 * 1024 * 1024 else {
            throw ErrorAplicacion.validacion(
                "Cada imagen debe pesar como máximo 5 MB."
            )
        }

        imagenes.append(datos)
    }

    public func eliminarImagen(indice: Int) {

        guard imagenes.indices.contains(indice) else {
            return
        }

        imagenes.remove(at: indice)
    }

    // MARK: - Publicar

    public func publicar() async {
        guard !publicando else { return }
        publicando = true

        estado = .procesando

        do {

            let tituloLimpio =
                titulo.trimmingCharacters(
                    in: .whitespacesAndNewlines
                )

            let descripcionLimpia =
                descripcion.trimmingCharacters(
                    in: .whitespacesAndNewlines
                )

            let direccionLimpia =
                direccion.trimmingCharacters(
                    in: .whitespacesAndNewlines
                )

            // Título
            guard tituloLimpio.count >= 3 else {
                throw ErrorAplicacion.validacion(
                    "El título debe tener al menos 3 caracteres."
                )
            }

            // Descripción
            guard descripcionLimpia.count >= 10 else {
                throw ErrorAplicacion.validacion(
                    "La descripción debe tener al menos 10 caracteres."
                )
            }

            // Categoría
            guard let categoriaId else {
                throw ErrorAplicacion.validacion(
                    "Selecciona una categoría."
                )
            }

            // Cantidad
            guard
                let cantidad = Double(
                    cantidadTexto
                        .replacingOccurrences(
                            of: ",",
                            with: "."
                        )
                ),
                cantidad > 0
            else {
                throw ErrorAplicacion.validacion(
                    "Ingresa una cantidad válida."
                )
            }

            // Fechas
            guard fechaVencimiento > Date() else {
                throw ErrorAplicacion.validacion(
                    "La fecha de vencimiento debe ser futura."
                )
            }

            guard fechaRecojo > Date() else {
                throw ErrorAplicacion.validacion(
                    "La fecha de recojo debe ser futura."
                )
            }

            // Dirección
            guard direccionLimpia.count >= 5 else {
                throw ErrorAplicacion.validacion(
                    "Ingresa una dirección válida."
                )
            }

            let distritoLimpio = distrito.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !distritoLimpio.isEmpty else {
                throw ErrorAplicacion.validacion("Ingresa un distrito válido.")
            }

            // Coordenada
            guard let coordenada else {
                throw ErrorAplicacion.validacion(
                    "Selecciona la ubicación de recojo."
                )
            }

            let nueva = NuevaPublicacion(
                titulo: tituloLimpio,
                descripcion: descripcionLimpia,
                categoriaId: categoriaId,
                cantidad: cantidad,
                unidad: unidad,
                unidadMedidaId: unidadMedidaId,
                fechaVencimiento: fechaVencimiento,
                fechaRecojo: fechaRecojo,
                direccion: direccionLimpia,
                distrito: distritoLimpio,
                coordenada: coordenada,
                imagenes: imagenes
            )

            let creada =
                try await casoUso.ejecutar(nueva)

            estado = .completado(
                "Alimento publicado correctamente."
            )

            alPublicar?(creada)
            publicando = false

        } catch {

            publicando = false
            estado = .error(
                error.localizedDescription
            )
        }
    }
}
