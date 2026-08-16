import Foundation

public final class RepositorioAutenticacionMock: RepositorioAutenticacion {

    public init() {}

    public func iniciarSesion(
        identificador: String,
        contrasena: String
    ) async throws -> SesionUsuario {

        try await Task.sleep(
            nanoseconds: 200_000_000
        )

        let usuario =
            identificador
                .lowercased()
                .contains("donante")
            ? DatosMock.usuarioDonante
            : DatosMock.usuarioReceptor

        return SesionUsuario(
            accessToken: "access-token-mock",
            refreshToken: "refresh-token-mock",
            usuario: usuario
        )
    }

    public func cerrarSesion() async throws {}
}
