import XCTest
@testable import FoodLinkCore

final class PublicacionesTests: XCTestCase {
    func testBuscarPorTexto() async throws {
        let casoUso = BuscarPublicacionesCasoUso(repositorio: RepositorioPublicacionesMock())
        let resultado = try await casoUso.ejecutar(
            filtro: FiltroPublicacion(texto: "pan", distanciaMaximaKm: 10)
        )
        XCTAssertEqual(resultado.count, 1)
        XCTAssertEqual(resultado.first?.titulo, "Pan francés del día")
    }

    func testPublicarAgregaPublicacionAlEstadoCompartido() async throws {
        let estado = EstadoFoodLinkMock(publicaciones: [], solicitudes: [])
        let repositorio = RepositorioPublicacionesMock(estado: estado)
        let casoUso = PublicarAlimentoCasoUso(repositorio: repositorio)
        let coordenada = try Coordenada(latitud: -11.877, longitud: -77.128)
        let nueva = NuevaPublicacion(
            titulo: "Frutas disponibles",
            descripcion: "Frutas frescas listas para recoger.",
            categoriaId: DatosMock.categoriaFrutas.id,
            cantidad: 5,
            unidad: "kg",
            fechaVencimiento: Date().addingTimeInterval(7_200),
            fechaRecojo: Date().addingTimeInterval(3_600),
            direccion: "Ventanilla, Callao",
            coordenada: coordenada,
            imagenes: []
        )

        let creada = try await casoUso.ejecutar(nueva)

        XCTAssertEqual(estado.publicaciones.count, 1)
        XCTAssertEqual(estado.publicaciones.first?.id, creada.id)
        XCTAssertEqual(creada.titulo, nueva.titulo)
    }
}
