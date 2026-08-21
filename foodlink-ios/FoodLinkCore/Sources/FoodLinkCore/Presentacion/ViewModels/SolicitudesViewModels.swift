import Foundation

@MainActor
public final class SolicitarDonacionViewModel {
    private let publicacion: PublicacionAlimento
    private let casoUso: CrearSolicitudCasoUso
    private var enviando = false

    public var cantidadTexto = ""
    public var beneficiariosTexto = ""
    public var fechaRecojo = Date().addingTimeInterval(3600)
    public var mensaje = ""
    public private(set) var estado: EstadoOperacion = .inactivo { didSet { alCambiarEstado?(estado) } }
    public var alCambiarEstado: ((EstadoOperacion) -> Void)?
    public var alCrearSolicitud: ((SolicitudDonacion) -> Void)?

    public init(publicacion: PublicacionAlimento, casoUso: CrearSolicitudCasoUso) {
        self.publicacion = publicacion
        self.casoUso = casoUso
    }

    public func enviar() async {
        guard !enviando else { return }
        enviando = true
        estado = .procesando
        do {
            guard let cantidad = Double(cantidadTexto.replacingOccurrences(of: ",", with: ".")) else {
                throw ErrorAplicacion.validacion("Ingresa una cantidad válida.")
            }
            guard let beneficiarios = Int(beneficiariosTexto) else {
                throw ErrorAplicacion.validacion("Ingresa la cantidad de beneficiarios.")
            }
            let nueva = NuevaSolicitud(
                publicacionId: publicacion.id,
                cantidad: cantidad,
                beneficiariosEstimados: beneficiarios,
                fechaRecojoPropuesta: fechaRecojo,
                mensaje: mensaje.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : mensaje
            )
            let creada = try await casoUso.ejecutar(nueva, cantidadDisponible: publicacion.cantidadDisponible)
            enviando = false
            estado = .completado("Solicitud enviada correctamente.")
            alCrearSolicitud?(creada)
        } catch {
            enviando = false
            estado = .error(error.localizedDescription)
        }
    }
}

@MainActor
public final class MisSolicitudesViewModel {
    private let casoUso: ListarMisSolicitudesCasoUso
    private let cancelarCasoUso: CancelarSolicitudCasoUso
    private var cancelando = false
    public var segmento: SegmentoSolicitudes = .activas
    public private(set) var estado: EstadoCarga<[SolicitudDonacion]> = .inactivo { didSet { alCambiarEstado?(estado) } }
    public var alCambiarEstado: ((EstadoCarga<[SolicitudDonacion]>) -> Void)?
    public var alMostrarMensaje: ((String) -> Void)?
    public var alCancelar: ((SolicitudDonacion) -> Void)?

    public init(
        casoUso: ListarMisSolicitudesCasoUso,
        cancelarCasoUso: CancelarSolicitudCasoUso
    ) {
        self.casoUso = casoUso
        self.cancelarCasoUso = cancelarCasoUso
    }

    public func seleccionar(_ segmento: SegmentoSolicitudes) async {
        self.segmento = segmento
        await cargar()
    }

    public func cargar() async {
        estado = .cargando
        do { estado = .exito(try await casoUso.ejecutar(segmento: segmento)) }
        catch { estado = .error(error.localizedDescription) }
    }

    public func cancelar(id: UUID) async {
        guard !cancelando else { return }
        cancelando = true
        do {
            let cancelada = try await cancelarCasoUso.ejecutar(id: id)
            cancelando = false
            alCancelar?(cancelada)
            alMostrarMensaje?("Solicitud cancelada.")
            await cargar()
        } catch {
            cancelando = false
            alMostrarMensaje?(error.localizedDescription)
        }
    }
}

@MainActor
public final class SolicitudesRecibidasViewModel {
    private let listarCasoUso: ListarSolicitudesRecibidasCasoUso
    private let responderCasoUso: ResponderSolicitudCasoUso
    public var mostrarPendientes = true
    public private(set) var estado: EstadoCarga<[SolicitudDonacion]> = .inactivo { didSet { alCambiarEstado?(estado) } }
    public var alCambiarEstado: ((EstadoCarga<[SolicitudDonacion]>) -> Void)?
    public var alMostrarMensaje: ((String) -> Void)?
    public var alResponder: ((UUID, EstadoSolicitud) -> Void)?

    public init(
        listarCasoUso: ListarSolicitudesRecibidasCasoUso,
        responderCasoUso: ResponderSolicitudCasoUso
    ) {
        self.listarCasoUso = listarCasoUso
        self.responderCasoUso = responderCasoUso
    }

    public func cargar() async {
        estado = .cargando
        do { estado = .exito(try await listarCasoUso.ejecutar(pendientes: mostrarPendientes)) }
        catch { estado = .error(error.localizedDescription) }
    }

    public func aceptar(id: UUID) async {
        do {
            _ = try await responderCasoUso.aceptar(id: id)
            alResponder?(id, .aceptada)
            alMostrarMensaje?("Solicitud aceptada.")
            await cargar()
        } catch { alMostrarMensaje?(error.localizedDescription) }
    }

    public func rechazar(id: UUID, motivo: String?) async {
        do {
            _ = try await responderCasoUso.rechazar(id: id, motivo: motivo)
            alResponder?(id, .rechazada)
            alMostrarMensaje?("Solicitud rechazada.")
            await cargar()
        } catch { alMostrarMensaje?(error.localizedDescription) }
    }
}
