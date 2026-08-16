import Foundation

@MainActor
public final class InicioReceptorViewModel {
    private let casoUso: ObtenerInicioReceptorCasoUso
    public private(set) var estado: EstadoCarga<InicioReceptor> = .inactivo { didSet { alCambiarEstado?(estado) } }
    public var alCambiarEstado: ((EstadoCarga<InicioReceptor>) -> Void)?

    public init(casoUso: ObtenerInicioReceptorCasoUso) { self.casoUso = casoUso }
    public func cargar() async {
        estado = .cargando
        do { estado = .exito(try await casoUso.ejecutar()) }
        catch { estado = .error(error.localizedDescription) }
    }
}

@MainActor
public final class InicioDonanteViewModel {
    private let casoUso: ObtenerInicioDonanteCasoUso
    public private(set) var estado: EstadoCarga<InicioDonante> = .inactivo { didSet { alCambiarEstado?(estado) } }
    public var alCambiarEstado: ((EstadoCarga<InicioDonante>) -> Void)?

    public init(casoUso: ObtenerInicioDonanteCasoUso) { self.casoUso = casoUso }
    public func cargar() async {
        estado = .cargando
        do { estado = .exito(try await casoUso.ejecutar()) }
        catch { estado = .error(error.localizedDescription) }
    }
}
