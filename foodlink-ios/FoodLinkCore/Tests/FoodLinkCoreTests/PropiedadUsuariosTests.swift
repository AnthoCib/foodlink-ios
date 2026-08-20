import XCTest
@testable import FoodLinkCore

final class PropiedadUsuariosTests: XCTestCase {
    func testPublicacionCreadaPerteneceAlDonanteAutenticado() async throws {
        let sesion = almacenSesion(usuario: DatosMock.usuarioDonante)
        let estado = EstadoFoodLinkMock(publicaciones: [], solicitudes: [])
        let repositorio = RepositorioPublicacionesMock(
            estado: estado,
            almacenSesion: sesion
        )

        let creada = try await repositorio.publicar(try nuevaPublicacion())

        XCTAssertEqual(creada.donanteId, DatosMock.usuarioDonante.id)
        XCTAssertEqual(creada.donanteNombre, DatosMock.usuarioDonante.nombre)
    }

    func testInicioDonanteIncluyeSoloPublicacionesYSolicitudesPropias() async throws {
        let publicacionA1 = publicacion(donante: DatosMock.usuarioDonante)
        let publicacionA2 = publicacion(donante: DatosMock.usuarioDonante)
        let publicacionB1 = publicacion(donante: DatosMock.usuarioDonanteAlterno)
        let solicitudes = [
            solicitud(publicacion: publicacionA1, receptor: DatosMock.usuarioReceptor),
            solicitud(publicacion: publicacionB1, receptor: DatosMock.usuarioReceptorAlterno)
        ]
        let repositorio = RepositorioPublicacionesMock(
            estado: EstadoFoodLinkMock(
                publicaciones: [publicacionA1, publicacionA2, publicacionB1],
                solicitudes: solicitudes
            ),
            almacenSesion: almacenSesion(usuario: DatosMock.usuarioDonante)
        )

        let inicio = try await repositorio.obtenerInicioDonante()

        XCTAssertEqual(Set(inicio.donacionesRecientes.map(\.id)), [publicacionA1.id, publicacionA2.id])
        XCTAssertEqual(inicio.solicitudesPendientes, 1)
    }

    func testSolicitudCreadaConservaIdentidadDelReceptor() async throws {
        let publicacion = publicacion(donante: DatosMock.usuarioDonante)
        let repositorio = RepositorioSolicitudesMock(
            estado: EstadoFoodLinkMock(publicaciones: [publicacion], solicitudes: []),
            almacenSesion: almacenSesion(usuario: DatosMock.usuarioReceptor)
        )

        let creada = try await repositorio.crear(nuevaSolicitud(publicacionId: publicacion.id))

        XCTAssertEqual(creada.solicitanteId, DatosMock.usuarioReceptor.id)
        XCTAssertEqual(creada.solicitanteNombre, DatosMock.usuarioReceptor.nombre)
    }

    func testMisSolicitudesQuedanAisladasPorReceptor() async throws {
        let publicacion = publicacion(donante: DatosMock.usuarioDonante)
        let solicitudX = solicitud(publicacion: publicacion, receptor: DatosMock.usuarioReceptor)
        let solicitudY = solicitud(publicacion: publicacion, receptor: DatosMock.usuarioReceptorAlterno)
        let repositorio = RepositorioSolicitudesMock(
            estado: EstadoFoodLinkMock(
                publicaciones: [publicacion],
                solicitudes: [solicitudX, solicitudY]
            ),
            almacenSesion: almacenSesion(usuario: DatosMock.usuarioReceptor)
        )

        let resultado = try await repositorio.listarMias(segmento: .activas)

        XCTAssertEqual(resultado.map(\.id), [solicitudX.id])
    }

    func testSolicitudesRecibidasQuedanAisladasPorDonante() async throws {
        let publicacionA = publicacion(donante: DatosMock.usuarioDonante)
        let publicacionB = publicacion(donante: DatosMock.usuarioDonanteAlterno)
        let solicitudA = solicitud(publicacion: publicacionA, receptor: DatosMock.usuarioReceptor)
        let solicitudB = solicitud(publicacion: publicacionB, receptor: DatosMock.usuarioReceptorAlterno)
        let repositorio = RepositorioSolicitudesMock(
            estado: EstadoFoodLinkMock(
                publicaciones: [publicacionA, publicacionB],
                solicitudes: [solicitudA, solicitudB]
            ),
            almacenSesion: almacenSesion(usuario: DatosMock.usuarioDonante)
        )

        let resultado = try await repositorio.listarRecibidas(pendientes: true)

        XCTAssertEqual(resultado.map(\.id), [solicitudA.id])
    }

    func testDonanteAjenoNoPuedeAceptar() async throws {
        let escenario = escenarioAutorizacion(usuario: DatosMock.usuarioDonante)

        await XCTAssertThrowsErrorAsync {
            _ = try await escenario.repositorio.aceptar(id: escenario.solicitud.id)
        }

        XCTAssertEqual(escenario.estado.solicitudes[0].estado, .pendiente)
        XCTAssertEqual(escenario.estado.publicaciones[0].cantidadDisponible, 10)
        XCTAssertEqual(escenario.estado.publicaciones[0].estado, .disponible)
    }

    func testDonantePropietarioPuedeAceptarYReservarStock() async throws {
        let escenario = escenarioAutorizacion(usuario: DatosMock.usuarioDonanteAlterno)

        let aceptada = try await escenario.repositorio.aceptar(id: escenario.solicitud.id)

        XCTAssertEqual(aceptada.estado, .aceptada)
        XCTAssertEqual(escenario.estado.publicaciones[0].cantidadDisponible, 6)
        XCTAssertEqual(escenario.estado.publicaciones[0].estado, .parcialmenteReservada)
    }

    func testDonanteAjenoNoPuedeRechazar() async throws {
        let escenario = escenarioAutorizacion(usuario: DatosMock.usuarioDonante)

        await XCTAssertThrowsErrorAsync {
            _ = try await escenario.repositorio.rechazar(
                id: escenario.solicitud.id,
                motivo: "Intento ajeno"
            )
        }

        XCTAssertEqual(escenario.estado.solicitudes[0].estado, .pendiente)
        XCTAssertNil(escenario.estado.solicitudes[0].motivoRechazo)
        XCTAssertEqual(escenario.estado.publicaciones[0].cantidadDisponible, 10)
    }

    func testCambioDeSesionCambiaAmbitoSinFiltrarDatosPrivados() async throws {
        let publicacionA = publicacion(donante: DatosMock.usuarioDonante)
        let publicacionB = publicacion(donante: DatosMock.usuarioDonanteAlterno)
        let solicitudA = solicitud(publicacion: publicacionA, receptor: DatosMock.usuarioReceptor)
        let solicitudB = solicitud(publicacion: publicacionB, receptor: DatosMock.usuarioReceptorAlterno)
        let sesion = almacenSesion(usuario: DatosMock.usuarioDonante)
        let repositorio = RepositorioSolicitudesMock(
            estado: EstadoFoodLinkMock(
                publicaciones: [publicacionA, publicacionB],
                solicitudes: [solicitudA, solicitudB]
            ),
            almacenSesion: sesion
        )

        let paraA = try await repositorio.listarRecibidas(pendientes: true)
        try sesion.guardar(sesionPara(DatosMock.usuarioDonanteAlterno))
        let paraB = try await repositorio.listarRecibidas(pendientes: true)

        XCTAssertEqual(paraA.map(\.id), [solicitudA.id])
        XCTAssertEqual(paraB.map(\.id), [solicitudB.id])
    }

    func testCatalogoPublicoContinuaListandoPublicacionesDeVariosDonantes() async throws {
        let publicacionA = publicacion(donante: DatosMock.usuarioDonante)
        let publicacionB = publicacion(donante: DatosMock.usuarioDonanteAlterno)
        let repositorio = RepositorioPublicacionesMock(
            estado: EstadoFoodLinkMock(
                publicaciones: [publicacionA, publicacionB],
                solicitudes: []
            ),
            almacenSesion: almacenSesion(usuario: DatosMock.usuarioReceptor)
        )

        let resultado = try await repositorio.buscar(filtro: FiltroPublicacion())

        XCTAssertEqual(Set(resultado.map(\.id)), [publicacionA.id, publicacionB.id])
    }

    private func escenarioAutorizacion(
        usuario: UsuarioResumen
    ) -> (
        solicitud: SolicitudDonacion,
        estado: EstadoFoodLinkMock,
        repositorio: RepositorioSolicitudesMock
    ) {
        let publicacion = publicacion(donante: DatosMock.usuarioDonanteAlterno)
        let solicitud = solicitud(
            publicacion: publicacion,
            receptor: DatosMock.usuarioReceptor,
            cantidad: 4
        )
        let estado = EstadoFoodLinkMock(
            publicaciones: [publicacion],
            solicitudes: [solicitud]
        )
        return (
            solicitud,
            estado,
            RepositorioSolicitudesMock(
                estado: estado,
                almacenSesion: almacenSesion(usuario: usuario)
            )
        )
    }

    private func publicacion(donante: UsuarioResumen) -> PublicacionAlimento {
        let base = DatosMock.publicaciones[0]
        return PublicacionAlimento(
            id: UUID(),
            titulo: "Publicación de \(donante.nombre)",
            descripcion: base.descripcion,
            categoria: base.categoria,
            cantidadTotal: 10,
            cantidadDisponible: 10,
            unidad: "kg",
            fechaVencimiento: base.fechaVencimiento,
            fechaRecojo: base.fechaRecojo,
            donanteId: donante.id,
            donanteNombre: donante.nombre,
            donanteTipo: "Persona",
            distrito: base.distrito,
            estado: .disponible
        )
    }

    private func solicitud(
        publicacion: PublicacionAlimento,
        receptor: UsuarioResumen,
        cantidad: Double = 2
    ) -> SolicitudDonacion {
        SolicitudDonacion(
            id: UUID(),
            publicacionId: publicacion.id,
            publicacionTitulo: publicacion.titulo,
            solicitanteId: receptor.id,
            solicitanteNombre: receptor.nombre,
            cantidadSolicitada: cantidad,
            unidad: publicacion.unidad,
            beneficiariosEstimados: 2,
            fechaRecojoPropuesta: Date().addingTimeInterval(3_600),
            estado: .pendiente,
            fechaCreacion: Date()
        )
    }

    private func nuevaPublicacion() throws -> NuevaPublicacion {
        NuevaPublicacion(
            titulo: "Canasta solidaria",
            descripcion: "Alimentos disponibles para compartir.",
            categoriaId: DatosMock.categoriaFrutas.id,
            cantidad: 5,
            unidad: "kg",
            fechaVencimiento: Date().addingTimeInterval(7_200),
            fechaRecojo: Date().addingTimeInterval(3_600),
            direccion: "Ventanilla, Callao",
            coordenada: try Coordenada(latitud: -11.877, longitud: -77.128),
            imagenes: []
        )
    }

    private func nuevaSolicitud(publicacionId: UUID) -> NuevaSolicitud {
        NuevaSolicitud(
            publicacionId: publicacionId,
            cantidad: 2,
            beneficiariosEstimados: 2,
            fechaRecojoPropuesta: Date().addingTimeInterval(3_600),
            mensaje: nil
        )
    }
}

private func almacenSesion(usuario: UsuarioResumen) -> AlmacenSesionMemoria {
    AlmacenSesionMemoria(sesionInicial: sesionPara(usuario))
}

private func sesionPara(_ usuario: UsuarioResumen) -> SesionUsuario {
    SesionUsuario(
        accessToken: "test",
        refreshToken: "test",
        usuario: usuario
    )
}

private func XCTAssertThrowsErrorAsync(
    _ expression: () async throws -> Void,
    file: StaticString = #filePath,
    line: UInt = #line
) async {
    do {
        try await expression()
        XCTFail("Se esperaba un error de autorización.", file: file, line: line)
    } catch {
        XCTAssertEqual(error as? ErrorAplicacion, .prohibido, file: file, line: line)
    }
}
