import Foundation

public struct ListarNotificacionesCasoUso {
    private let repositorio: any RepositorioNotificaciones
    public init(repositorio: any RepositorioNotificaciones) { self.repositorio = repositorio }
    public func ejecutar(filtro: FiltroNotificacion) async throws -> [Notificacion] {
        try await repositorio.listar(filtro: filtro)
    }
}

public struct MarcarNotificacionLeidaCasoUso {
    private let repositorio: any RepositorioNotificaciones
    public init(repositorio: any RepositorioNotificaciones) { self.repositorio = repositorio }
    public func ejecutar(id: UUID) async throws { try await repositorio.marcarLeida(id: id) }
}

public struct ObtenerPerfilCasoUso {
    private let repositorio: any RepositorioPerfil
    public init(repositorio: any RepositorioPerfil) { self.repositorio = repositorio }
    public func ejecutar() async throws -> PerfilUsuario { try await repositorio.obtenerPerfil() }
}

public struct ActualizarPerfilCasoUso {
    private let repositorio: any RepositorioPerfil
    public init(repositorio: any RepositorioPerfil) { self.repositorio = repositorio }

    public func ejecutar(_ perfil: PerfilUsuario) async throws -> PerfilUsuario {
        var validado = perfil
        validado.nombreCompleto = try Validador.longitud(perfil.nombreCompleto, campo: "nombre completo", minimo: 3, maximo: 100)
        validado.correo = try Validador.correo(perfil.correo)
        validado.telefono = try Validador.telefono(perfil.telefono)
        if let direccion = perfil.direccion, !direccion.isEmpty {
            validado.direccion = try Validador.longitud(direccion, campo: "dirección", minimo: 5, maximo: 160)
        }
        return try await repositorio.actualizarPerfil(validado)
    }
}
