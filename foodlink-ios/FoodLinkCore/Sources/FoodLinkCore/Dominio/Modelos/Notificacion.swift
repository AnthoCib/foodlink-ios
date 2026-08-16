import Foundation

public struct Notificacion: Codable, Equatable, Identifiable {
    public let id: UUID
    public let tipo: String
    public let titulo: String
    public let mensaje: String
    public let estado: EstadoNotificacion
    public let fechaCreacion: Date

    public init(
        id: UUID,
        tipo: String,
        titulo: String,
        mensaje: String,
        estado: EstadoNotificacion,
        fechaCreacion: Date
    ) {
        self.id = id
        self.tipo = tipo
        self.titulo = titulo
        self.mensaje = mensaje
        self.estado = estado
        self.fechaCreacion = fechaCreacion
    }
}

public struct ResumenImpacto: Codable, Equatable {
    public let donaciones: Int
    public let kilogramos: Double
    public let personasBeneficiadas: Int

    public init(donaciones: Int, kilogramos: Double, personasBeneficiadas: Int) {
        self.donaciones = donaciones
        self.kilogramos = kilogramos
        self.personasBeneficiadas = personasBeneficiadas
    }
}

public struct InicioReceptor: Codable, Equatable {
    public let impacto: ResumenImpacto
    public let publicacionesCercanas: [PublicacionAlimento]
    public let categorias: [CategoriaAlimento]

    public init(impacto: ResumenImpacto, publicacionesCercanas: [PublicacionAlimento], categorias: [CategoriaAlimento]) {
        self.impacto = impacto
        self.publicacionesCercanas = publicacionesCercanas
        self.categorias = categorias
    }
}

public struct InicioDonante: Codable, Equatable {
    public let impacto: ResumenImpacto
    public let donacionesRecientes: [PublicacionAlimento]
    public let solicitudesPendientes: Int

    public init(impacto: ResumenImpacto, donacionesRecientes: [PublicacionAlimento], solicitudesPendientes: Int) {
        self.impacto = impacto
        self.donacionesRecientes = donacionesRecientes
        self.solicitudesPendientes = solicitudesPendientes
    }
}
