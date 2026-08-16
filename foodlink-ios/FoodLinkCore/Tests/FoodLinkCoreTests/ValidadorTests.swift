import XCTest
@testable import FoodLinkCore

final class ValidadorTests: XCTestCase {
    func testCorreoValido() throws {
        XCTAssertEqual(try Validador.correo("  USUARIO@correo.com "), "usuario@correo.com")
    }

    func testContrasenaCortaFalla() {
        XCTAssertThrowsError(try Validador.contrasena("abc1"))
    }

    func testCantidadMayorDisponibleFalla() {
        XCTAssertThrowsError(try Validador.cantidad(12, disponible: 10))
    }

    func testCoordenadasValidas() throws {
        let coordenada = try Coordenada(latitud: -11.87, longitud: -77.07)
        XCTAssertEqual(coordenada.latitud, -11.87)
    }
}
