import Foundation

public enum CredencialesDemo {
    public static let receptorCorreo = DatosMock.usuarioReceptor.correo
    public static let receptorUsuario = "receptor123"
    public static let receptorContrasena = "Receptor123"
    public static let donanteCorreo = DatosMock.usuarioDonante.correo
    public static let donanteUsuario = "donante123"
    public static let donanteContrasena = "Donante123"
    public static let receptorAlternoCorreo = DatosMock.usuarioReceptorAlterno.correo
    public static let receptorAlternoUsuario = "receptor456"
    public static let receptorAlternoContrasena = "Receptor456"
    public static let donanteAlternoCorreo = DatosMock.usuarioDonanteAlterno.correo
    public static let donanteAlternoUsuario = "donante456"
    public static let donanteAlternoContrasena = "Donante456"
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

        let identificadorNormalizado = identificador
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
        let usuario: UsuarioResumen
        if [CredencialesDemo.receptorCorreo, CredencialesDemo.receptorUsuario]
            .contains(identificadorNormalizado),
           contrasena == CredencialesDemo.receptorContrasena {
            usuario = DatosMock.usuarioReceptor
        } else if [CredencialesDemo.donanteCorreo, CredencialesDemo.donanteUsuario]
            .contains(identificadorNormalizado),
                  contrasena == CredencialesDemo.donanteContrasena {
            usuario = DatosMock.usuarioDonante
        } else if [CredencialesDemo.receptorAlternoCorreo, CredencialesDemo.receptorAlternoUsuario]
            .contains(identificadorNormalizado),
                  contrasena == CredencialesDemo.receptorAlternoContrasena {
            usuario = DatosMock.usuarioReceptorAlterno
        } else if [CredencialesDemo.donanteAlternoCorreo, CredencialesDemo.donanteAlternoUsuario]
            .contains(identificadorNormalizado),
                  contrasena == CredencialesDemo.donanteAlternoContrasena {
            usuario = DatosMock.usuarioDonanteAlterno
        } else {
            throw ErrorAplicacion.validacion("Usuario/correo o contraseña incorrectos.")
        }

        return SesionUsuario(
            accessToken: "access-token-mock",
            refreshToken: "refresh-token-mock",
            usuario: usuario
        )
    }

    public func cerrarSesion() async throws {}
}
