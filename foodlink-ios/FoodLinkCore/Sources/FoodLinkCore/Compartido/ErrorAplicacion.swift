import Foundation

public enum ErrorAplicacion: LocalizedError, Equatable {
    case validacion(String)
    case noAutorizado
    case prohibido
    case noEncontrado(String)
    case conflicto(String)
    case sinConexion
    case respuestaInvalida
    case servidor(codigo: Int, mensaje: String)
    case desconocido(String)

    public var errorDescription: String? {
        switch self {
        case .validacion(let mensaje):
            return mensaje
        case .noAutorizado:
            return "Tu sesión no es válida o ha expirado."
        case .prohibido:
            return "No tienes permiso para realizar esta operación."
        case .noEncontrado(let mensaje):
            return mensaje
        case .conflicto(let mensaje):
            return mensaje
        case .sinConexion:
            return "No se pudo conectar con el servidor. Revisa tu conexión."
        case .respuestaInvalida:
            return "La respuesta recibida no tiene el formato esperado."
        case .servidor(_, let mensaje):
            return mensaje
        case .desconocido(let mensaje):
            return mensaje
        }
    }
}
