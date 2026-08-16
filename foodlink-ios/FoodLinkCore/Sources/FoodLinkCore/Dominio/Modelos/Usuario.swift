import Foundation

public struct UsuarioResumen: Codable, Equatable, Identifiable {
    public let id: UUID
    public let nombre: String
    public let correo: String
    public let rol: RolUsuario
    public let fotoURL: URL?

    public init(id: UUID, nombre: String, correo: String, rol: RolUsuario, fotoURL: URL? = nil) {
        self.id = id
        self.nombre = nombre
        self.correo = correo
        self.rol = rol
        self.fotoURL = fotoURL
    }
}

public struct SesionUsuario: Codable, Equatable {
    public let accessToken: String
    public let refreshToken: String
    public let usuario: UsuarioResumen

    public init(accessToken: String, refreshToken: String, usuario: UsuarioResumen) {
        self.accessToken = accessToken
        self.refreshToken = refreshToken
        self.usuario = usuario
    }
}

public struct PerfilUsuario: Codable, Equatable, Identifiable {
    public let id: UUID
    public var nombreCompleto: String
    public var correo: String
    public var telefono: String
    public var rol: RolUsuario
    public var direccion: String?
    public var distrito: String?
    public var organizacion: String?
    public var fotoURL: URL?
    public var donacionesRealizadas: Int
    public var kilogramosMovilizados: Double

    public init(
        id: UUID,
        nombreCompleto: String,
        correo: String,
        telefono: String,
        rol: RolUsuario,
        direccion: String? = nil,
        distrito: String? = nil,
        organizacion: String? = nil,
        fotoURL: URL? = nil,
        donacionesRealizadas: Int = 0,
        kilogramosMovilizados: Double = 0
    ) {
        self.id = id
        self.nombreCompleto = nombreCompleto
        self.correo = correo
        self.telefono = telefono
        self.rol = rol
        self.direccion = direccion
        self.distrito = distrito
        self.organizacion = organizacion
        self.fotoURL = fotoURL
        self.donacionesRealizadas = donacionesRealizadas
        self.kilogramosMovilizados = kilogramosMovilizados
    }
}
