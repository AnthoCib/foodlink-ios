import Foundation

public struct CategoriaAlimento: Codable, Equatable, Identifiable {
    public let id: UUID
    public let codigo: String
    public let nombre: String
    public let icono: String?

    public init(id: UUID, codigo: String, nombre: String, icono: String? = nil) {
        self.id = id
        self.codigo = codigo
        self.nombre = nombre
        self.icono = icono
    }
}

public struct UnidadMedida: Codable, Equatable, Identifiable {
    public let id: UUID
    public let codigo: String
    public let nombre: String
    public let tipo: String

    public init(id: UUID, codigo: String, nombre: String, tipo: String) {
        self.id = id
        self.codigo = codigo
        self.nombre = nombre
        self.tipo = tipo
    }
}

public struct PublicacionAlimento: Codable, Equatable, Identifiable {
    public let id: UUID
    public let titulo: String
    public let descripcion: String
    public let categoria: CategoriaAlimento
    public let cantidadTotal: Double
    public let cantidadDisponible: Double
    public let unidad: String
    public let fechaVencimiento: Date
    public let fechaRecojo: Date?
    public let donanteId: UUID
    public let donanteNombre: String
    public let donanteTipo: String
    public let distrito: String
    public let direccionReferencia: String?
    public let coordenada: Coordenada?
    public let distanciaKilometros: Double?
    public let imagenesURL: [URL]
    public let imagenPrincipalDatos: Data?
    public let estado: EstadoPublicacion
    public let calificacion: Double?
    public let cantidadResenas: Int?

    public init(
        id: UUID,
        titulo: String,
        descripcion: String,
        categoria: CategoriaAlimento,
        cantidadTotal: Double,
        cantidadDisponible: Double,
        unidad: String,
        fechaVencimiento: Date,
        fechaRecojo: Date? = nil,
        donanteId: UUID,
        donanteNombre: String,
        donanteTipo: String,
        distrito: String,
        direccionReferencia: String? = nil,
        coordenada: Coordenada? = nil,
        distanciaKilometros: Double? = nil,
        imagenesURL: [URL] = [],
        imagenPrincipalDatos: Data? = nil,
        estado: EstadoPublicacion,
        calificacion: Double? = nil,
        cantidadResenas: Int? = nil
    ) {
        self.id = id
        self.titulo = titulo
        self.descripcion = descripcion
        self.categoria = categoria
        self.cantidadTotal = cantidadTotal
        self.cantidadDisponible = cantidadDisponible
        self.unidad = unidad
        self.fechaVencimiento = fechaVencimiento
        self.fechaRecojo = fechaRecojo
        self.donanteId = donanteId
        self.donanteNombre = donanteNombre
        self.donanteTipo = donanteTipo
        self.distrito = distrito
        self.direccionReferencia = direccionReferencia
        self.coordenada = coordenada
        self.distanciaKilometros = distanciaKilometros
        self.imagenesURL = imagenesURL
        self.imagenPrincipalDatos = imagenPrincipalDatos
        self.estado = estado
        self.calificacion = calificacion
        self.cantidadResenas = cantidadResenas
    }
}

public struct FiltroPublicacion: Equatable {
    public var texto: String
    public var categoriaId: UUID?
    public var disponibilidad: String?
    public var distanciaMaximaKm: Double
    public var tipoDonante: String?
    public var distrito: String?

    public init(
        texto: String = "",
        categoriaId: UUID? = nil,
        disponibilidad: String? = nil,
        distanciaMaximaKm: Double = 10,
        tipoDonante: String? = nil,
        distrito: String? = nil
    ) {
        self.texto = texto
        self.categoriaId = categoriaId
        self.disponibilidad = disponibilidad
        self.distanciaMaximaKm = distanciaMaximaKm
        self.tipoDonante = tipoDonante
        self.distrito = distrito
    }
}

public struct NuevaPublicacion: Equatable {
    public let titulo: String
    public let descripcion: String
    public let categoriaId: UUID
    public let cantidad: Double
    public let unidad: String
    public let unidadMedidaId: UUID?
    public let fechaVencimiento: Date
    public let fechaRecojo: Date
    public let direccion: String
    public let distrito: String
    public let coordenada: Coordenada
    public let imagenes: [Data]

    public init(
        titulo: String,
        descripcion: String,
        categoriaId: UUID,
        cantidad: Double,
        unidad: String,
        unidadMedidaId: UUID? = nil,
        fechaVencimiento: Date,
        fechaRecojo: Date,
        direccion: String,
        distrito: String = "Ventanilla",
        coordenada: Coordenada,
        imagenes: [Data]
    ) {
        self.titulo = titulo
        self.descripcion = descripcion
        self.categoriaId = categoriaId
        self.cantidad = cantidad
        self.unidad = unidad
        self.unidadMedidaId = unidadMedidaId
        self.fechaVencimiento = fechaVencimiento
        self.fechaRecojo = fechaRecojo
        self.direccion = direccion
        self.distrito = distrito
        self.coordenada = coordenada
        self.imagenes = imagenes
    }
}
