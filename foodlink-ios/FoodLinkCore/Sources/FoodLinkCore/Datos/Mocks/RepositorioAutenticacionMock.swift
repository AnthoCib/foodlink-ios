import Foundation

public enum CredencialesDemo {
    public static let receptorCorreo = DatosMock.usuarioReceptor.correo
    public static let receptorContrasena = "Receptor123"
    public static let donanteCorreo = DatosMock.usuarioDonante.correo
    public static let donanteContrasena = "Donante123"
}

public final class RepositorioAutenticacionMock: RepositorioAutenticacion {

    public init() {}

    public func iniciarSesion(
        identificador: String,
        contrasena: String
    ) async throws -> SesionUsuario {

        try await Task.sleep(
            nanoseconds: 200_000_000
        )

        let correo = identificador.lowercased()
        let usuario: UsuarioResumen
        if correo == CredencialesDemo.receptorCorreo,
           contrasena == CredencialesDemo.receptorContrasena {
            usuario = DatosMock.usuarioReceptor
        } else if correo == CredencialesDemo.donanteCorreo,
                  contrasena == CredencialesDemo.donanteContrasena {
            usuario = DatosMock.usuarioDonante
        } else {
            throw ErrorAplicacion.validacion("Correo o contraseña incorrectos.")
        }

        return SesionUsuario(
            accessToken: "access-token-mock",
            refreshToken: "refresh-token-mock",
            usuario: usuario
        )
    }

    public func cerrarSesion() async throws {}
}
