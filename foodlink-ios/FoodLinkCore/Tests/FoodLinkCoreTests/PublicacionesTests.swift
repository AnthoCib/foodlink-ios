import XCTest
@testable import FoodLinkCore

final class PublicacionesTests: XCTestCase {
    func testCatalogoMockTieneCategoriasYPublicacionesSuficientes() {
        XCTAssertGreaterThanOrEqual(DatosMock.categorias.count, 10)
        XCTAssertGreaterThanOrEqual(DatosMock.publicaciones.count, 12)
    }

    func testPublicacionesMockTienenDatosConsistentes() {
        let categorias = Set(DatosMock.categorias.map(\.id))
        let ahora = Date()

        for publicacion in DatosMock.publicaciones {
            XCTAssertTrue(categorias.contains(publicacion.categoria.id))
            XCTAssertGreaterThanOrEqual(publicacion.cantidadDisponible, 0)
            XCTAssertLessThanOrEqual(publicacion.cantidadDisponible, publicacion.cantidadTotal)
            XCTAssertNotNil(publicacion.fechaRecojo)
            XCTAssertGreaterThan(publicacion.fechaRecojo ?? .distantPast, ahora)
            XCTAssertTrue(
                !publicacion.imagenesURL.isEmpty
                    || publicacion.imagenPrincipalDatos != nil
                    || publicacion.categoria.icono != nil
            )
        }
    }

    func testIdsMockNoSeRepiten() {
        let idsCategorias = DatosMock.categorias.map(\.id)
        let idsPublicaciones = DatosMock.publicaciones.map(\.id)

        XCTAssertEqual(Set(idsCategorias).count, idsCategorias.count)
        XCTAssertEqual(Set(idsPublicaciones).count, idsPublicaciones.count)
    }

    func testPublicacionesDemoTienenImagenPrincipal() {
        XCTAssertTrue(DatosMock.publicaciones.allSatisfy { !$0.imagenesURL.isEmpty })
    }

    func testPublicarConImagenConservaImagenPrincipalEnMock() async throws {
        let estado = EstadoFoodLinkMock(publicaciones: [])
        let repositorio = RepositorioPublicacionesMock(
            estado: estado,
            almacenSesion: almacenSesionDonante()
        )
        let imagen = Data([0x01, 0x02, 0x03])
        let nueva = NuevaPublicacion(
            titulo: "Canasta de verduras",
            descripcion: "Verduras frescas para compartir.",
            categoriaId: DatosMock.categoriaFrutas.id,
            cantidad: 2,
            unidad: "kg",
            fechaVencimiento: Date().addingTimeInterval(86_400),
            fechaRecojo: Date().addingTimeInterval(3_600),
            direccion: "Ventanilla",
            coordenada: try Coordenada(latitud: -11.877, longitud: -77.128),
            imagenes: [imagen]
        )

        let creada = try await repositorio.publicar(nueva)

        XCTAssertEqual(creada.imagenPrincipalDatos, imagen)
        XCTAssertEqual(estado.publicaciones.first?.imagenPrincipalDatos, imagen)
    }

    @MainActor
    func testDoblePublicacionSoloCreaUna() async throws {
        let repositorio = RepositorioPublicacionesContador()
        let viewModel = PublicarAlimentoViewModel(
            casoUso: PublicarAlimentoCasoUso(repositorio: repositorio),
            repositorio: repositorio
        )
        viewModel.titulo = "Frutas frescas"
        viewModel.descripcion = "Frutas frescas listas para recoger."
        viewModel.categoriaId = DatosMock.categoriaFrutas.id
        viewModel.cantidadTexto = "5"
        viewModel.unidad = "kg"
        viewModel.fechaVencimiento = Date().addingTimeInterval(7_200)
        viewModel.fechaRecojo = Date().addingTimeInterval(3_600)
        viewModel.direccion = "Ventanilla, Callao"
        viewModel.coordenada = try Coordenada(latitud: -11.877, longitud: -77.128)

        async let primero: Void = viewModel.publicar()
        async let segundo: Void = viewModel.publicar()
        _ = await (primero, segundo)

        XCTAssertEqual(repositorio.intentos, 1)
    }

    func testListarPublicacionesDisponibles() async throws {
        let casoUso = BuscarPublicacionesCasoUso(
            repositorio: RepositorioPublicacionesMock(
                almacenSesion: almacenSesionDonante()
            )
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
            repositorio: RepositorioPublicacionesMock(
                estado: estado,
                almacenSesion: almacenSesionDonante()
            )
        )

        let resultado = try await casoUso.ejecutar(id: publicacion.id)

        XCTAssertEqual(resultado, publicacion)
    }

    func testBuscarPorTexto() async throws {
        let casoUso = BuscarPublicacionesCasoUso(
            repositorio: RepositorioPublicacionesMock(
                almacenSesion: almacenSesionDonante()
            )
        )
        let resultado = try await casoUso.ejecutar(
            filtro: FiltroPublicacion(texto: "pan", distanciaMaximaKm: 10)
        )
        XCTAssertEqual(resultado.count, 1)
        XCTAssertEqual(resultado.first?.titulo, "Pan francés del día")
    }

    func testPublicarAgregaPublicacionAlEstadoCompartido() async throws {
        let estado = EstadoFoodLinkMock(publicaciones: [], solicitudes: [])
        let repositorio = RepositorioPublicacionesMock(
            estado: estado,
            almacenSesion: almacenSesionDonante()
        )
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

private final class RepositorioPublicacionesContador: RepositorioPublicaciones {
    private(set) var intentos = 0

    func listarCategorias() async throws -> [CategoriaAlimento] { throw ErrorAplicacion.respuestaInvalida }
    func listarUnidadesMedida() async throws -> [UnidadMedida] { throw ErrorAplicacion.respuestaInvalida }
    func buscar(filtro: FiltroPublicacion) async throws -> [PublicacionAlimento] { throw ErrorAplicacion.respuestaInvalida }
    func buscarCercanas(coordenada: Coordenada, radioKm: Double) async throws -> [PublicacionAlimento] { throw ErrorAplicacion.respuestaInvalida }
    func obtenerDetalle(id: UUID) async throws -> PublicacionAlimento { throw ErrorAplicacion.respuestaInvalida }
    func obtenerInicioReceptor() async throws -> InicioReceptor { throw ErrorAplicacion.respuestaInvalida }
    func obtenerInicioDonante() async throws -> InicioDonante { throw ErrorAplicacion.respuestaInvalida }

    func publicar(_ nuevaPublicacion: NuevaPublicacion) async throws -> PublicacionAlimento {
        intentos += 1
        try await Task.sleep(nanoseconds: 100_000_000)
        return PublicacionAlimento(
            id: UUID(),
            titulo: nuevaPublicacion.titulo,
            descripcion: nuevaPublicacion.descripcion,
            categoria: DatosMock.categoriaFrutas,
            cantidadTotal: nuevaPublicacion.cantidad,
            cantidadDisponible: nuevaPublicacion.cantidad,
            unidad: nuevaPublicacion.unidad,
            fechaVencimiento: nuevaPublicacion.fechaVencimiento,
            fechaRecojo: nuevaPublicacion.fechaRecojo,
            donanteId: DatosMock.usuarioDonante.id,
            donanteNombre: "Donante actual",
            donanteTipo: "Persona",
            distrito: "Ventanilla",
            direccionReferencia: nuevaPublicacion.direccion,
            coordenada: nuevaPublicacion.coordenada,
            estado: .disponible
        )
    }
}

private func almacenSesionDonante() -> AlmacenSesionMemoria {
    AlmacenSesionMemoria(
        sesionInicial: SesionUsuario(
            accessToken: "test",
            refreshToken: "test",
            usuario: DatosMock.usuarioDonante
        )
    )
}
