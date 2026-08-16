import Foundation

@MainActor
public final class NotificacionesViewModel {
    private let listarCasoUso: ListarNotificacionesCasoUso
    private let marcarCasoUso: MarcarNotificacionLeidaCasoUso
    public var filtro: FiltroNotificacion = .todas
    public private(set) var estado: EstadoCarga<[Notificacion]> = .inactivo { didSet { alCambiarEstado?(estado) } }
    public var alCambiarEstado: ((EstadoCarga<[Notificacion]>) -> Void)?

    public init(listarCasoUso: ListarNotificacionesCasoUso, marcarCasoUso: MarcarNotificacionLeidaCasoUso) {
        self.listarCasoUso = listarCasoUso
        self.marcarCasoUso = marcarCasoUso
    }

    public func cargar() async {
        estado = .cargando
        do { estado = .exito(try await listarCasoUso.ejecutar(filtro: filtro)) }
        catch { estado = .error(error.localizedDescription) }
    }

    public func seleccionarFiltro(_ filtro: FiltroNotificacion) async {
        self.filtro = filtro
        await cargar()
    }

    public func marcarLeida(id: UUID) async {
        do {
            try await marcarCasoUso.ejecutar(id: id)
            await cargar()
        } catch {
            estado = .error(error.localizedDescription)
        }
    }
}

@MainActor
public final class PerfilViewModel {
    private let obtenerCasoUso: ObtenerPerfilCasoUso
    private let actualizarCasoUso: ActualizarPerfilCasoUso
    public private(set) var estado: EstadoCarga<PerfilUsuario> = .inactivo { didSet { alCambiarEstado?(estado) } }
    public private(set) var operacion: EstadoOperacion = .inactivo { didSet { alCambiarOperacion?(operacion) } }
    public var alCambiarEstado: ((EstadoCarga<PerfilUsuario>) -> Void)?
    public var alCambiarOperacion: ((EstadoOperacion) -> Void)?

    public init(obtenerCasoUso: ObtenerPerfilCasoUso, actualizarCasoUso: ActualizarPerfilCasoUso) {
        self.obtenerCasoUso = obtenerCasoUso
        self.actualizarCasoUso = actualizarCasoUso
    }

    public func cargar() async {
        estado = .cargando
        do { estado = .exito(try await obtenerCasoUso.ejecutar()) }
        catch { estado = .error(error.localizedDescription) }
    }

    public func guardar(_ perfil: PerfilUsuario) async {
        operacion = .procesando
        do {
            let actualizado = try await actualizarCasoUso.ejecutar(perfil)
            estado = .exito(actualizado)
            operacion = .completado("Perfil actualizado.")
        } catch {
            operacion = .error(error.localizedDescription)
        }
    }
}
