import Foundation

public struct SolicitudDonacion: Codable, Equatable, Identifiable {
    public let id: UUID
    public let publicacionId: UUID
    public let publicacionTitulo: String
    public let imagenURL: URL?
    public let solicitanteId: UUID
    public let solicitanteNombre: String
    public let cantidadSolicitada: Double
    public let unidad: String
    public let beneficiariosEstimados: Int
    public let mensaje: String?
    public let motivoRechazo: String?
    public let fechaRecojoPropuesta: Date
    public let estado: EstadoSolicitud
    public let fechaCreacion: Date

    public init(
        id: UUID,
        publicacionId: UUID,
        publicacionTitulo: String,
        imagenURL: URL? = nil,
        solicitanteId: UUID,
        solicitanteNombre: String,
        cantidadSolicitada: Double,
        unidad: String,
        beneficiariosEstimados: Int,
        mensaje: String? = nil,
        motivoRechazo: String? = nil,
        fechaRecojoPropuesta: Date,
        estado: EstadoSolicitud,
        fechaCreacion: Date
    ) {
        self.id = id
        self.publicacionId = publicacionId
        self.publicacionTitulo = publicacionTitulo
        self.imagenURL = imagenURL
        self.solicitanteId = solicitanteId
        self.solicitanteNombre = solicitanteNombre
        self.cantidadSolicitada = cantidadSolicitada
        self.unidad = unidad
        self.beneficiariosEstimados = beneficiariosEstimados
        self.mensaje = mensaje
        self.motivoRechazo = motivoRechazo
        self.fechaRecojoPropuesta = fechaRecojoPropuesta
        self.estado = estado
        self.fechaCreacion = fechaCreacion
    }
}

public struct NuevaSolicitud: Equatable {
    public let publicacionId: UUID
    public let cantidad: Double
    public let beneficiariosEstimados: Int
    public let fechaRecojoPropuesta: Date
    public let mensaje: String?

    public init(
        publicacionId: UUID,
        cantidad: Double,
        beneficiariosEstimados: Int,
        fechaRecojoPropuesta: Date,
        mensaje: String?
    ) {
        self.publicacionId = publicacionId
        self.cantidad = cantidad
        self.beneficiariosEstimados = beneficiariosEstimados
        self.fechaRecojoPropuesta = fechaRecojoPropuesta
        self.mensaje = mensaje
    }
}
