import Foundation


@MainActor
public final class DetalleAlimentoViewModel {

    // MARK: - Dependencias

    private let publicacionId: UUID
    private let casoUso: ObtenerDetallePublicacionCasoUso

    // MARK: - Estado

    public private(set) var esFavorito = false {
        didSet {
            alCambiarFavorito?(esFavorito)
        }
    }

    public private(set) var estado:
        EstadoCarga<PublicacionAlimento> = .inactivo {
        didSet {
            alCambiarEstado?(estado)
        }
    }

    // MARK: - Bindings

    public var alCambiarEstado:
        ((EstadoCarga<PublicacionAlimento>) -> Void)?

    public var alCambiarFavorito:
        ((Bool) -> Void)?

    // MARK: - Init

    public init(
        publicacionId: UUID,
        casoUso: ObtenerDetallePublicacionCasoUso
    ) {
        self.publicacionId = publicacionId
        self.casoUso = casoUso
    }

    // MARK: - Cargar detalle

    public func cargar() async {

        estado = .cargando

        do {

            let publicacion =
                try await casoUso.ejecutar(
                    id: publicacionId
                )

            estado = .exito(publicacion)

        } catch {

            estado = .error(
                error.localizedDescription
            )
        }
    }

    // MARK: - Favorito

    public func alternarFavorito() {
        esFavorito.toggle()
    }
}

@MainActor
public final class MapaViewModel {
    private let casoUso: BuscarPublicacionesCercanasCasoUso
    public var ubicacionActual: Coordenada?
    public var radioKm: Double = 10
    public private(set) var estado: EstadoCarga<[PublicacionAlimento]> = .inactivo { didSet { alCambiarEstado?(estado) } }
    public var alCambiarEstado: ((EstadoCarga<[PublicacionAlimento]>) -> Void)?

    public init(casoUso: BuscarPublicacionesCercanasCasoUso) { self.casoUso = casoUso }

    public func cargar() async {
        guard let ubicacionActual else {
            estado = .error("No se pudo obtener tu ubicación actual.")
            return
        }
        estado = .cargando
        do {
            estado = .exito(try await casoUso.ejecutar(coordenada: ubicacionActual, radioKm: radioKm))
        } catch {
            estado = .error(error.localizedDescription)
        }
    }
}
