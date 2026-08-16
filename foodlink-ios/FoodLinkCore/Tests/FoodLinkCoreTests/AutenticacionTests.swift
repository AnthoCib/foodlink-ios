import XCTest
@testable import FoodLinkCore

final class AutenticacionTests: XCTestCase {
    func testIniciarSesionGuardaSesion() async throws {
        let almacen = AlmacenSesionMemoria()
        let casoUso = IniciarSesionCasoUso(
            repositorio: RepositorioAutenticacionMock(),
            almacenSesion: almacen
        )

        let sesion = try await casoUso.ejecutar(
            identificador: "receptor@foodlink.pe",
            contrasena: "clave123"
        )

        XCTAssertEqual(sesion.usuario.rol, .receptor)
        XCTAssertNotNil(try almacen.obtener())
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
}
