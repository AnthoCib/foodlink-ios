import XCTest
@testable import FoodLinkCore

final class PublicacionesTests: XCTestCase {
    func testListarPublicacionesDisponibles() async throws {
        let casoUso = BuscarPublicacionesCasoUso(
            repositorio: RepositorioPublicacionesMock()
        )

        let resultado = try await casoUso.ejecutar(
            filtro: FiltroPublicacion()
        )

        XCTAssertFalse(resultado.isEmpty)
        XCTAssertTrue(resultado.allSatisfy { $0.estado == .disponible })
    }

    func testObtenerDetalleDevuelvePublicacionSeleccionada() async throws {
        let publicaciones = DatosMock.publicaciones
        let publicacion = publicaciones[1]
        let estado = EstadoFoodLinkMock(
            publicaciones: publicaciones,
            solicitudes: []
        )
        let casoUso = ObtenerDetallePublicacionCasoUso(
            repositorio: RepositorioPublicacionesMock(estado: estado)
        )

        let resultado = try await casoUso.ejecutar(id: publicacion.id)

        XCTAssertEqual(resultado, publicacion)
    }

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
        XCTAssertEqual(creada.categoria.id, DatosMock.categoriaFrutas.id)
        XCTAssertEqual(creada.estado, .disponible)

        let listado = try await BuscarPublicacionesCasoUso(
            repositorio: repositorio
        ).ejecutar(filtro: FiltroPublicacion())

        XCTAssertEqual(listado.first?.id, creada.id)
    }
}
