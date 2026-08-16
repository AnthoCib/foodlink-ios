import Foundation

struct InicioSesionRequestDTO: Encodable {
    let identificador: String
    let contrasena: String
}

struct CrearSolicitudRequestDTO: Encodable {
    let cantidad: Double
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
    let titulo: String
    let descripcion: String
    let categoriaId: UUID
    let cantidad: Double
    let unidad: String
    let fechaVencimiento: Date
    let fechaRecojo: Date
    let direccion: String
    let latitud: Double
    let longitud: Double
    // Las imágenes deben enviarse con multipart/form-data en el adaptador iOS/backend definitivo.
}
