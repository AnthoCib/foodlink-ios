import XCTest
@testable import FoodLinkCore

final class AutenticacionTests: XCTestCase {
    func testLoginReceptorPorCorreo() async throws {
        let almacen = AlmacenSesionMemoria()
        let casoUso = IniciarSesionCasoUso(
            repositorio: RepositorioAutenticacionMock(),
            almacenSesion: almacen
        )

        let sesion = try await casoUso.ejecutar(
            identificador: CredencialesDemo.receptorCorreo,
            contrasena: CredencialesDemo.receptorContrasena
        )

        XCTAssertEqual(sesion.usuario.rol, .receptor)
        XCTAssertNotNil(try almacen.obtener())
    }

    func testLoginReceptorPorUsername() async throws {
        let sesion = try await crearCasoUso().ejecutar(
            identificador: "  RECEPTOR123 ",
            contrasena: CredencialesDemo.receptorContrasena
        )

        XCTAssertEqual(sesion.usuario.rol, .receptor)
    }

    func testRutaInicialMuestraOnboarding() throws {
        let casoUso = ResolverRutaInicialCasoUso(
            almacenSesion: AlmacenSesionMemoria(),
            preferencias: AlmacenPreferenciasMemoria(onboardingCompletado: false)
        )
        XCTAssertEqual(try casoUso.ejecutar(), .onboarding)
    }

    func testRutaInicialMuestraLoginSinSesion() throws {
        let casoUso = ResolverRutaInicialCasoUso(
            almacenSesion: AlmacenSesionMemoria(),
            preferencias: AlmacenPreferenciasMemoria(onboardingCompletado: true)
        )

        XCTAssertEqual(try casoUso.ejecutar(), .inicioSesion)
    }

    func testRutaInicialRestauraReceptor() throws {
        let sesion = SesionUsuario(
            accessToken: "access-token",
            refreshToken: "refresh-token",
            usuario: DatosMock.usuarioReceptor
        )
        let casoUso = ResolverRutaInicialCasoUso(
            almacenSesion: AlmacenSesionMemoria(sesionInicial: sesion),
            preferencias: AlmacenPreferenciasMemoria(onboardingCompletado: true)
        )

        XCTAssertEqual(try casoUso.ejecutar(), .inicioReceptor)
    }

    func testRutaInicialRestauraDonante() throws {
        let sesion = SesionUsuario(
            accessToken: "access-token",
            refreshToken: "refresh-token",
            usuario: DatosMock.usuarioDonante
        )
        let casoUso = ResolverRutaInicialCasoUso(
            almacenSesion: AlmacenSesionMemoria(sesionInicial: sesion),
            preferencias: AlmacenPreferenciasMemoria(onboardingCompletado: true)
        )

        XCTAssertEqual(try casoUso.ejecutar(), .inicioDonante)
    }

    func testRutaInicialNoAbreRaizMovilParaAdministrador() throws {
        let sesion = SesionUsuario(
            accessToken: "access-token",
            refreshToken: "refresh-token",
            usuario: UsuarioResumen(
                id: UUID(),
                nombre: "Administrador",
                correo: "admin@foodlink.test",
                rol: .administrador
            )
        )
        let casoUso = ResolverRutaInicialCasoUso(
            almacenSesion: AlmacenSesionMemoria(sesionInicial: sesion),
            preferencias: AlmacenPreferenciasMemoria(onboardingCompletado: true)
        )

        XCTAssertEqual(try casoUso.ejecutar(), .rolNoSoportado)
    }

    func testOnboardingOmitidoQuedaCompletado() async {
        let preferencias = AlmacenPreferenciasMemoria(onboardingCompletado: false)
        let viewModel = await OnboardingViewModel(preferencias: preferencias)

        await viewModel.omitir()

        XCTAssertTrue(preferencias.onboardingCompletado)
    }

    func testOnboardingCompletadoTrasUltimaPagina() async {
        let preferencias = AlmacenPreferenciasMemoria(onboardingCompletado: false)
        let viewModel = await OnboardingViewModel(preferencias: preferencias)

        await viewModel.siguiente()
        await viewModel.siguiente()
        await viewModel.siguiente()

        XCTAssertTrue(preferencias.onboardingCompletado)
    }

    func testLoginDonantePorCorreo() async throws {
        let almacen = AlmacenSesionMemoria()
        let casoUso = IniciarSesionCasoUso(
            repositorio: RepositorioAutenticacionMock(),
            almacenSesion: almacen
        )

        let sesion = try await casoUso.ejecutar(
            identificador: CredencialesDemo.donanteCorreo,
            contrasena: CredencialesDemo.donanteContrasena
        )

        XCTAssertEqual(sesion.usuario.rol, .donante)
        XCTAssertEqual(try almacen.obtener()?.usuario.rol, .donante)
    }

    func testLoginDonantePorUsername() async throws {
        let sesion = try await crearCasoUso().ejecutar(
            identificador: "DONANTE123",
            contrasena: CredencialesDemo.donanteContrasena
        )

        XCTAssertEqual(sesion.usuario.rol, .donante)
    }

    func testLoginConCorreoVacioFalla() async {
        await verificarLoginInvalido(correo: "", contrasena: "Clave123")
    }

    func testLoginConUsernameInvalidoFallaConMensajeSeguro() async {
        await verificarLoginInvalido(
            correo: "usuario-desconocido",
            contrasena: "Clave123",
            mensajeEsperado: "Usuario/correo o contraseña incorrectos."
        )
    }

    func testLoginConCorreoInvalidoFalla() async {
        await verificarLoginInvalido(
            correo: "correo@invalido",
            contrasena: "Clave123",
            mensajeEsperado: "Ingresa un correo electrónico válido."
        )
    }

    func testLoginConContrasenaVaciaFalla() async {
        await verificarLoginInvalido(correo: CredencialesDemo.receptorCorreo, contrasena: "")
    }

    func testLoginConContrasenaInvalidaFalla() async {
        await verificarLoginInvalido(correo: CredencialesDemo.receptorCorreo, contrasena: "solo-letras")
    }

    func testLoginConCredencialesIncorrectasFalla() async {
        await verificarLoginInvalido(
            correo: CredencialesDemo.receptorCorreo,
            contrasena: "Incorrecta123",
            mensajeEsperado: "Usuario/correo o contraseña incorrectos."
        )
    }

    @MainActor
    func testDobleInicioDeSesionSoloAutenticaUnaVez() async {
        let repositorio = RepositorioAutenticacionContador()
        let viewModel = InicioSesionViewModel(
            casoUso: IniciarSesionCasoUso(
                repositorio: repositorio,
                almacenSesion: AlmacenSesionMemoria()
            )
        )
        viewModel.identificador = CredencialesDemo.receptorCorreo
        viewModel.contrasena = CredencialesDemo.receptorContrasena

        async let primero: Void = viewModel.iniciarSesion()
        async let segundo: Void = viewModel.iniciarSesion()
        _ = await (primero, segundo)

        XCTAssertEqual(repositorio.intentos, 1)
    }

    func testCerrarSesionEliminaSesionYNoSeRestaura() async throws {
        let sesion = SesionUsuario(
            accessToken: "access-token",
            refreshToken: "refresh-token",
            usuario: DatosMock.usuarioReceptor
        )
        let almacen = AlmacenSesionMemoria(sesionInicial: sesion)
        let preferencias = AlmacenPreferenciasMemoria(onboardingCompletado: true)
        let casoUso = CerrarSesionCasoUso(
            repositorio: RepositorioAutenticacionMock(),
            almacenSesion: almacen
        )

        try await casoUso.ejecutar()

        XCTAssertNil(try almacen.obtener())
        XCTAssertEqual(
            try ResolverRutaInicialCasoUso(
                almacenSesion: almacen,
                preferencias: preferencias
            ).ejecutar(),
            .inicioSesion
        )
    }

    private func crearCasoUso(
        almacen: AlmacenSesionMemoria = AlmacenSesionMemoria()
    ) -> IniciarSesionCasoUso {
        IniciarSesionCasoUso(
            repositorio: RepositorioAutenticacionMock(),
            almacenSesion: almacen
        )
    }

    private func verificarLoginInvalido(
        correo: String,
        contrasena: String,
        mensajeEsperado: String? = nil
    ) async {
        let almacen = AlmacenSesionMemoria()
        let casoUso = crearCasoUso(almacen: almacen)

        do {
            _ = try await casoUso.ejecutar(
                identificador: correo,
                contrasena: contrasena
            )
            XCTFail("El login debía fallar.")
        } catch {
            XCTAssertNil(try? almacen.obtener())
            if let mensajeEsperado {
                XCTAssertEqual(error.localizedDescription, mensajeEsperado)
            }
        }
    }
}

private final class RepositorioAutenticacionContador: RepositorioAutenticacion {
    private(set) var intentos = 0

    func iniciarSesion(identificador: String, contrasena: String) async throws -> SesionUsuario {
        intentos += 1
        try await Task.sleep(nanoseconds: 100_000_000)
        return SesionUsuario(
            accessToken: "access-token",
            refreshToken: "refresh-token",
            usuario: DatosMock.usuarioReceptor
        )
    }

    func cerrarSesion() async throws {}
}
