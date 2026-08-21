import Foundation

@MainActor
public final class ExplorarViewModel {
    private let casoUso: BuscarPublicacionesCasoUso
    public var filtro = FiltroPublicacion()
    public private(set) var categorias: [CategoriaAlimento] = []
    public private(set) var publicaciones: [PublicacionAlimento] = []
    public private(set) var estado: EstadoCarga<[PublicacionAlimento]> = .inactivo { didSet { alCambiarEstado?(estado) } }
    public var alCambiarEstado: ((EstadoCarga<[PublicacionAlimento]>) -> Void)?

    public init(casoUso: BuscarPublicacionesCasoUso) { self.casoUso = casoUso }

    public func cargar() async {
        estado = .cargando
        do {
            publicaciones = try await casoUso.ejecutar(filtro: filtro)
#if DEBUG
            print("EXPLORAR VIEWMODEL RECIBIÓ \(publicaciones.count) PUBLICACIONES")
#endif
            // El catálogo alimenta filtros, pero no debe descartar publicaciones válidas.
            categorias = (try? await casoUso.listarCategorias()) ?? []
            estado = .exito(publicaciones)
        } catch {
            estado = .error(error.localizedDescription)
        }
    }

    public func buscar(texto: String) async {
        filtro.texto = texto.trimmingCharacters(in: .whitespacesAndNewlines)
        await recargarPublicaciones()
    }

    public func aplicarFiltro(_ nuevoFiltro: FiltroPublicacion) async {
        filtro = nuevoFiltro
        await recargarPublicaciones()
    }

    private func recargarPublicaciones() async {
        estado = .cargando
        do {
            publicaciones = try await casoUso.ejecutar(filtro: filtro)
#if DEBUG
            print("EXPLORAR VIEWMODEL RECIBIÓ \(publicaciones.count) PUBLICACIONES")
#endif
            estado = .exito(publicaciones)
        } catch {
            estado = .error(error.localizedDescription)
        }
    }
}

@MainActor
public final class FiltrosViewModel {
    public var filtro: FiltroPublicacion
    public private(set) var errorValidacion: String?
    public var alAplicar: ((FiltroPublicacion) -> Void)?

    public init(filtroInicial: FiltroPublicacion) { self.filtro = filtroInicial }

    public func seleccionarCategoria(_ id: UUID?) { filtro.categoriaId = id }
    public func seleccionarDisponibilidad(_ valor: String?) { filtro.disponibilidad = valor }
    public func seleccionarTipoDonante(_ valor: String?) { filtro.tipoDonante = valor }
    public func cambiarDistancia(_ valor: Double) { filtro.distanciaMaximaKm = valor }

    public func limpiar() {
        filtro = FiltroPublicacion(texto: filtro.texto)
        errorValidacion = nil
    }

    public func aplicar() {
        do {
            _ = try Validador.distanciaKilometros(filtro.distanciaMaximaKm)
            errorValidacion = nil
            alAplicar?(filtro)
        } catch {
            errorValidacion = error.localizedDescription
        }
    }
}
