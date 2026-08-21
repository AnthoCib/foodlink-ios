import Foundation

public struct CrearSolicitudCasoUso {
    private let repositorio: any RepositorioSolicitudes
    public init(repositorio: any RepositorioSolicitudes) { self.repositorio = repositorio }

    public func ejecutar(_ solicitud: NuevaSolicitud, cantidadDisponible: Double) async throws -> SolicitudDonacion {
        _ = try Validador.cantidad(solicitud.cantidad, disponible: cantidadDisponible)
        _ = try Validador.enteroPositivo(solicitud.beneficiariosEstimados, campo: "La cantidad de beneficiarios")
        _ = try Validador.fechaFutura(solicitud.fechaRecojoPropuesta, campo: "La fecha de recojo")
        if let mensaje = solicitud.mensaje, mensaje.count > 300 {
            throw ErrorAplicacion.validacion("El mensaje no debe superar los 300 caracteres.")
        }
        return try await repositorio.crear(solicitud)
    }
}

public struct ListarMisSolicitudesCasoUso {
    private let repositorio: any RepositorioSolicitudes
    public init(repositorio: any RepositorioSolicitudes) { self.repositorio = repositorio }
    public func ejecutar(segmento: SegmentoSolicitudes) async throws -> [SolicitudDonacion] {
        try await repositorio.listarMias(segmento: segmento)
    }
}

public struct ListarSolicitudesRecibidasCasoUso {
    private let repositorio: any RepositorioSolicitudes
    public init(repositorio: any RepositorioSolicitudes) { self.repositorio = repositorio }
    public func ejecutar(pendientes: Bool) async throws -> [SolicitudDonacion] {
        try await repositorio.listarRecibidas(pendientes: pendientes)
    }
}

public struct CancelarSolicitudCasoUso {
    private let repositorio: any RepositorioSolicitudes
    public init(repositorio: any RepositorioSolicitudes) { self.repositorio = repositorio }

    public func ejecutar(id: UUID) async throws -> SolicitudDonacion {
        try await repositorio.cancelar(id: id)
    }
}

public struct ResponderSolicitudCasoUso {
    private let repositorio: any RepositorioSolicitudes
    public init(repositorio: any RepositorioSolicitudes) { self.repositorio = repositorio }

    public func aceptar(id: UUID) async throws -> SolicitudDonacion {
        try await repositorio.aceptar(id: id)
    }

    public func rechazar(id: UUID, motivo: String?) async throws -> SolicitudDonacion {
        guard let motivo = motivo?.trimmingCharacters(in: .whitespacesAndNewlines), !motivo.isEmpty else {
            throw ErrorAplicacion.validacion("El motivo de rechazo es obligatorio.")
        }
        guard motivo.count <= 500 else {
            throw ErrorAplicacion.validacion("El motivo no debe superar los 500 caracteres.")
        }
        return try await repositorio.rechazar(id: id, motivo: motivo)
    }
}
