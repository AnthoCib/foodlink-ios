import Foundation

struct InicioSesionRequestDTO: Encodable {
    let identificador: String
    let contrasena: String
}

struct CrearSolicitudRequestDTO: Encodable {
    let cantidadSolicitada: Double
    let beneficiariosEstimados: Int
    let fechaRecojoPropuesta: Date
    let mensaje: String?
}

struct RechazarSolicitudRequestDTO: Encodable {
    let motivo: String?
}

struct ActualizarPerfilRequestDTO: Encodable {
    let nombreCompleto: String
    let correo: String
    let telefono: String
    let direccion: String?
    let distrito: String?
    let organizacion: String?
}

struct CrearPublicacionRequestDTO: Encodable {
    let categoriaId: UUID
    let unidadMedidaId: UUID
    let titulo: String
    let descripcion: String
    let cantidad: Double
    let fechaVencimiento: Date
    let imagenUrl: URL?
    let direccionRecojo: String
    let distrito: String
    let latitud: Double
    let longitud: Double
}

struct LoginResponseDTO: Decodable {
    let tipo: String
    let accessToken: String
    let refreshToken: String
    let expiraEnSegundos: Int
    let usuario: UsuarioResponseDTO
}

struct UsuarioResponseDTO: Decodable {
    let id: UUID
    let username: String
    let correo: String
    let nombres: String
    let roles: Set<RolUsuario>
}

struct CategoriaResponseDTO: Decodable {
    let id: UUID
    let codigo: String
    let nombre: String
    let activo: Bool
}

struct UnidadMedidaResponseDTO: Decodable {
    let id: UUID
    let codigo: String
    let nombre: String
    let tipo: String
    let activo: Bool
}

struct PublicacionResponseDTO: Decodable {
    let id: UUID
    let donanteId: UUID
    let donanteNombre: String
    let categoriaId: UUID
    let categoria: String
    let unidadMedidaId: UUID
    let unidadMedida: String
    let titulo: String
    let descripcion: String
    let cantidadTotal: Double
    let cantidadDisponible: Double
    let fechaVencimiento: Date
    let estado: EstadoPublicacion
    let imagenUrl: URL?
    let direccionRecojo: String?
    let distrito: String?
    let latitud: Double
    let longitud: Double
}

struct PublicacionCercanaResponseDTO: Decodable {
    let id: UUID
    let titulo: String
    let categoria: String
    let unidadMedida: String
    let cantidadDisponible: Double
    let imagenUrl: URL?
    let distrito: String
    let latitud: Double
    let longitud: Double
    let fechaVencimiento: Date
    let distanciaMetros: Double
}

struct SolicitudResponseDTO: Decodable {
    let id: UUID
    let publicacionId: UUID
    let publicacionTitulo: String
    let receptorId: UUID
    let receptorNombre: String
    let cantidadSolicitada: Double
    let beneficiariosEstimados: Int
    let mensaje: String?
    let fechaRecojoPropuesta: Date
    let estado: EstadoSolicitud
    let motivoRespuesta: String?
    let fechaCreacion: Date
}

struct ReservaResponseDTO: Decodable {
    let id: UUID
    let solicitudId: UUID
    let estado: String
}
