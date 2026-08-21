import Foundation

public struct RespuestaAPI<Datos: Decodable>: Decodable {
    public let exito: Bool
    public let mensaje: String
    public let datos: Datos?
    public let errores: [CampoErrorAPI]
    public let fecha: String?
    public let trazaId: String?

    public init(
        exito: Bool,
        mensaje: String,
        datos: Datos?,
        errores: [CampoErrorAPI] = [],
        fecha: String? = nil,
        trazaId: String? = nil
    ) {
        self.exito = exito
        self.mensaje = mensaje
        self.datos = datos
        self.errores = errores
        self.fecha = fecha
        self.trazaId = trazaId
    }
}

public struct CampoErrorAPI: Decodable, Equatable {
    public let campo: String
    public let mensaje: String
}

public struct ErrorAPI: Decodable {
    public let codigo: String?
    public let mensaje: String
    public let estado: Int?
    public let ruta: String?
    public let correlationId: String?
    public let erroresValidacion: [String]

    enum CodingKeys: String, CodingKey {
        case codigo = "code"
        case mensaje = "message"
        case estado = "status"
        case ruta = "path"
        case correlationId
        case erroresValidacion = "validationErrors"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        codigo = try container.decodeIfPresent(String.self, forKey: .codigo)
        mensaje = try container.decodeIfPresent(String.self, forKey: .mensaje)
            ?? "Ocurrió un error en el servidor."
        estado = try container.decodeIfPresent(Int.self, forKey: .estado)
        ruta = try container.decodeIfPresent(String.self, forKey: .ruta)
        correlationId = try container.decodeIfPresent(String.self, forKey: .correlationId)
        erroresValidacion = try container.decodeIfPresent([String].self, forKey: .erroresValidacion) ?? []
    }
}

public struct Pagina<Elemento: Decodable>: Decodable {
    public let contenido: [Elemento]
    public let pagina: Int
    public let tamano: Int
    public let totalElementos: Int
    public let totalPaginas: Int
    public let ultima: Bool

    public init(
        contenido: [Elemento],
        pagina: Int,
        tamano: Int,
        totalElementos: Int,
        totalPaginas: Int,
        ultima: Bool
    ) {
        self.contenido = contenido
        self.pagina = pagina
        self.tamano = tamano
        self.totalElementos = totalElementos
        self.totalPaginas = totalPaginas
        self.ultima = ultima
    }


    enum CodingKeys: String, CodingKey {
        case contenido, pagina, totalElementos, totalPaginas, ultima
        case tamano = "tamanio"
    }
}
