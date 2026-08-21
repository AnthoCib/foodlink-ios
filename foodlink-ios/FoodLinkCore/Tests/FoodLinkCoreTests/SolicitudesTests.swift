import XCTest
@testable import FoodLinkCore

final class SolicitudesTests: XCTestCase {
    func testPendientesReceptorContieneUnicamentePendiente() async throws {
        let (repositorio, _) = crearRepositorioConTodosLosEstados(
            usuario: DatosMock.usuarioReceptor
        )

        let resultado = try await repositorio.listarMias(segmento: .activas)

        XCTAssertFalse(resultado.isEmpty)
        XCTAssertTrue(resultado.allSatisfy { $0.estado == .pendiente })
    }

    func testAceptadasContieneUnicamenteAceptada() async throws {
        let (repositorio, _) = crearRepositorioConTodosLosEstados(
            usuario: DatosMock.usuarioReceptor
        )

        let resultado = try await repositorio.listarMias(segmento: .completadas)

        XCTAssertFalse(resultado.isEmpty)
        XCTAssertTrue(resultado.allSatisfy { $0.estado == .aceptada })
    }

    func testCanceladasAgrupaRechazadaCanceladaYExpirada() async throws {
        let (repositorio, _) = crearRepositorioConTodosLosEstados(
            usuario: DatosMock.usuarioReceptor
        )

        let resultado = try await repositorio.listarMias(segmento: .canceladas)

        XCTAssertEqual(Set(resultado.map(\.estado)), [.rechazada, .cancelada, .expirada])
    }

    func testPendientesDonanteContieneUnicamentePendiente() async throws {
        let (repositorio, _) = crearRepositorioConTodosLosEstados(
            usuario: DatosMock.usuarioDonante
        )

        let resultado = try await repositorio.listarRecibidas(pendientes: true)

        XCTAssertFalse(resultado.isEmpty)
        XCTAssertTrue(resultado.allSatisfy { $0.estado == .pendiente })
    }

    func testRespondidasDonanteNoContienePendiente() async throws {
        let (repositorio, _) = crearRepositorioConTodosLosEstados(
            usuario: DatosMock.usuarioDonante
        )

        let resultado = try await repositorio.listarRecibidas(pendientes: false)

        XCTAssertEqual(
            Set(resultado.map(\.estado)),
            [.aceptada, .rechazada, .cancelada, .expirada]
        )
        XCTAssertFalse(resultado.contains { $0.estado == .pendiente })
    }

    @MainActor
    func testDobleSolicitudSoloCreaUna() async throws {
        let publicacion = DatosMock.publicaciones[0]
        let repositorio = RepositorioSolicitudesContador(publicacion: publicacion)
        let viewModel = SolicitarDonacionViewModel(
            publicacion: publicacion,
            casoUso: CrearSolicitudCasoUso(repositorio: repositorio)
        )
        viewModel.cantidadTexto = "2"
        viewModel.beneficiariosTexto = "3"
        viewModel.fechaRecojo = Date().addingTimeInterval(3_600)

        async let primero: Void = viewModel.enviar()
        async let segundo: Void = viewModel.enviar()
        _ = await (primero, segundo)

        XCTAssertEqual(repositorio.intentos, 1)
    }

    func testCrearSolicitudLaAgregaAlEstadoCompartido() async throws {
        let publicacion = DatosMock.publicaciones[0]
        let estado = EstadoFoodLinkMock(publicaciones: [publicacion], solicitudes: [])
        let repositorio = RepositorioSolicitudesMock(
            estado: estado,
            almacenSesion: almacenSesion(usuario: DatosMock.usuarioReceptor)
        )
        let casoUso = CrearSolicitudCasoUso(repositorio: repositorio)
        let nueva = NuevaSolicitud(
            publicacionId: publicacion.id,
            cantidad: 2,
            beneficiariosEstimados: 4,
            fechaRecojoPropuesta: Date().addingTimeInterval(3_600),
            mensaje: "Podemos recoger esta tarde."
        )

        let creada = try await casoUso.ejecutar(
            nueva,
            cantidadDisponible: publicacion.cantidadDisponible
        )

        XCTAssertEqual(estado.solicitudes.count, 1)
        XCTAssertEqual(estado.solicitudes.first?.id, creada.id)
        XCTAssertEqual(creada.estado, .pendiente)
    }

    func testCrearSolicitudRechazaCantidadCero() async throws {
        let publicacion = DatosMock.publicaciones[0]
        let casoUso = CrearSolicitudCasoUso(
            repositorio: RepositorioSolicitudesMock(
                estado: EstadoFoodLinkMock(
                    publicaciones: [publicacion],
                    solicitudes: []
                ),
                almacenSesion: almacenSesion(usuario: DatosMock.usuarioReceptor)
            )
        )
        let nueva = NuevaSolicitud(
            publicacionId: publicacion.id,
            cantidad: 0,
            beneficiariosEstimados: 1,
            fechaRecojoPropuesta: Date().addingTimeInterval(3_600),
            mensaje: nil
        )

        do {
            _ = try await casoUso.ejecutar(
                nueva,
                cantidadDisponible: publicacion.cantidadDisponible
            )
            XCTFail("Una cantidad cero debe rechazarse.")
        } catch {
            XCTAssertNotNil(error as? ErrorAplicacion)
        }
    }

    func testCrearSolicitudRechazaCantidadNegativa() async throws {
        let publicacion = DatosMock.publicaciones[0]
        let casoUso = CrearSolicitudCasoUso(
            repositorio: RepositorioSolicitudesMock(
                estado: EstadoFoodLinkMock(
                    publicaciones: [publicacion],
                    solicitudes: []
                ),
                almacenSesion: almacenSesion(usuario: DatosMock.usuarioReceptor)
            )
        )
        let nueva = NuevaSolicitud(
            publicacionId: publicacion.id,
            cantidad: -1,
            beneficiariosEstimados: 1,
            fechaRecojoPropuesta: Date().addingTimeInterval(3_600),
            mensaje: nil
        )

        do {
            _ = try await casoUso.ejecutar(
                nueva,
                cantidadDisponible: publicacion.cantidadDisponible
            )
            XCTFail("Una cantidad negativa debe rechazarse.")
        } catch {
            XCTAssertNotNil(error as? ErrorAplicacion)
        }
    }

    func testCrearSolicitudRechazaCantidadMayorADisponible() async throws {
        let publicacion = DatosMock.publicaciones[0]
        let casoUso = CrearSolicitudCasoUso(
            repositorio: RepositorioSolicitudesMock(
                estado: EstadoFoodLinkMock(
                    publicaciones: [publicacion],
                    solicitudes: []
                ),
                almacenSesion: almacenSesion(usuario: DatosMock.usuarioReceptor)
            )
        )
        let nueva = NuevaSolicitud(
            publicacionId: publicacion.id,
            cantidad: publicacion.cantidadDisponible + 1,
            beneficiariosEstimados: 1,
            fechaRecojoPropuesta: Date().addingTimeInterval(3_600),
            mensaje: nil
        )

        do {
            _ = try await casoUso.ejecutar(
                nueva,
                cantidadDisponible: publicacion.cantidadDisponible
            )
            XCTFail("Una cantidad mayor a la disponible debe rechazarse.")
        } catch {
            XCTAssertNotNil(error as? ErrorAplicacion)
        }
    }

    func testSolicitudCreadaApareceEnListadoActivoDelMismoRepositorio() async throws {
        let publicacion = DatosMock.publicaciones[0]
        let estado = EstadoFoodLinkMock(
            publicaciones: [publicacion],
            solicitudes: []
        )
        let repositorio = RepositorioSolicitudesMock(
            estado: estado,
            almacenSesion: almacenSesion(usuario: DatosMock.usuarioReceptor)
        )
        let crear = CrearSolicitudCasoUso(repositorio: repositorio)
        let listar = ListarMisSolicitudesCasoUso(repositorio: repositorio)
        let nueva = NuevaSolicitud(
            publicacionId: publicacion.id,
            cantidad: 2,
            beneficiariosEstimados: 3,
            fechaRecojoPropuesta: Date().addingTimeInterval(3_600),
            mensaje: "Solicitud compartida"
        )

        let creada = try await crear.ejecutar(
            nueva,
            cantidadDisponible: publicacion.cantidadDisponible
        )
        let activas = try await listar.ejecutar(segmento: .activas)

        XCTAssertEqual(activas.first?.id, creada.id)
        XCTAssertEqual(activas.first?.estado, .pendiente)
    }

    func testAceptarSolicitudActualizaEstadoCompartido() async throws {
        let estado = EstadoFoodLinkMock()
        let repositorio = RepositorioSolicitudesMock(
            estado: estado,
            almacenSesion: almacenSesion(usuario: DatosMock.usuarioDonante)
        )
        let pendiente = try XCTUnwrap(
            estado.solicitudes.first(where: { $0.estado == .pendiente })
        )
        let casoUso = ResponderSolicitudCasoUso(repositorio: repositorio)

        let aceptada = try await casoUso.aceptar(id: pendiente.id)

        XCTAssertEqual(aceptada.estado, .aceptada)
        XCTAssertNil(aceptada.motivoRechazo)
        XCTAssertEqual(
            estado.solicitudes.first(where: { $0.id == pendiente.id })?.estado,
            .aceptada
        )
    }

    func testRechazarSolicitudActualizaEstadoCompartido() async throws {
        let estado = EstadoFoodLinkMock()
        let repositorio = RepositorioSolicitudesMock(
            estado: estado,
            almacenSesion: almacenSesion(usuario: DatosMock.usuarioDonante)
        )
        let pendiente = try XCTUnwrap(
            estado.solicitudes.first(where: { $0.estado == .pendiente })
        )
        let casoUso = ResponderSolicitudCasoUso(repositorio: repositorio)

        let rechazada = try await casoUso.rechazar(
            id: pendiente.id,
            motivo: "No hay disponibilidad suficiente."
        )

        XCTAssertEqual(rechazada.estado, .rechazada)
        XCTAssertEqual(
            estado.solicitudes.first(where: { $0.id == pendiente.id })?.estado,
            .rechazada
        )
        XCTAssertEqual(rechazada.motivoRechazo, "No hay disponibilidad suficiente.")
        XCTAssertEqual(rechazada.mensaje, pendiente.mensaje)
        XCTAssertEqual(
            estado.solicitudes.first(where: { $0.id == pendiente.id })?.motivoRechazo,
            "No hay disponibilidad suficiente."
        )
    }

    func testSolicitudVisibleParaDonanteYEstadoActualizadoParaReceptor() async throws {
        let publicacion = DatosMock.publicaciones[0]
        let estado = EstadoFoodLinkMock(
            publicaciones: [publicacion],
            solicitudes: []
        )
        let sesion = almacenSesion(usuario: DatosMock.usuarioReceptor)
        let repositorio = RepositorioSolicitudesMock(
            estado: estado,
            almacenSesion: sesion
        )
        let crear = CrearSolicitudCasoUso(repositorio: repositorio)
        let listarDonante = ListarSolicitudesRecibidasCasoUso(repositorio: repositorio)
        let listarReceptor = ListarMisSolicitudesCasoUso(repositorio: repositorio)
        let nueva = NuevaSolicitud(
            publicacionId: publicacion.id,
            cantidad: 3,
            beneficiariosEstimados: 5,
            fechaRecojoPropuesta: Date().addingTimeInterval(3_600),
            mensaje: nil
        )

        let creada = try await crear.ejecutar(
            nueva,
            cantidadDisponible: publicacion.cantidadDisponible
        )
        try sesion.guardar(sesionPara(DatosMock.usuarioDonante))
        let recibidas = try await listarDonante.ejecutar(pendientes: true)

        XCTAssertEqual(recibidas.first?.id, creada.id)

        _ = try await ResponderSolicitudCasoUso(repositorio: repositorio)
            .aceptar(id: creada.id)

        try sesion.guardar(sesionPara(DatosMock.usuarioReceptor))
        let visibles = try await listarReceptor.ejecutar(segmento: .completadas)
        XCTAssertEqual(visibles.first?.id, creada.id)
        XCTAssertEqual(visibles.first?.estado, .aceptada)
    }

    func testNoPermiteResolverNuevamenteUnaSolicitudResuelta() async throws {
        let estado = EstadoFoodLinkMock()
        let repositorio = RepositorioSolicitudesMock(
            estado: estado,
            almacenSesion: almacenSesion(usuario: DatosMock.usuarioDonante)
        )
        let pendiente = try XCTUnwrap(
            estado.solicitudes.first(where: { $0.estado == .pendiente })
        )
        let casoUso = ResponderSolicitudCasoUso(repositorio: repositorio)

        _ = try await casoUso.aceptar(id: pendiente.id)

        do {
            _ = try await casoUso.rechazar(
                id: pendiente.id,
                motivo: "Ya fue aceptada."
            )
            XCTFail("Una solicitud resuelta no debe poder resolverse otra vez.")
        } catch {
            XCTAssertNotNil(error as? ErrorAplicacion)
        }
    }

    func testAceptarReservaCantidadExactaDelStock() async throws {
        let escenario = crearEscenarioStock(cantidadesSolicitadas: [4])

        _ = try await escenario.repositorioSolicitudes.aceptar(
            id: escenario.solicitudes[0].id
        )

        XCTAssertEqual(escenario.estado.publicaciones[0].cantidadDisponible, 6)
        XCTAssertEqual(escenario.estado.publicaciones[0].cantidadTotal, 10)
        XCTAssertEqual(escenario.estado.publicaciones[0].estado, .parcialmenteReservada)
    }

    func testAceptarTodoElStockDejaPublicacionReservada() async throws {
        let escenario = crearEscenarioStock(cantidadesSolicitadas: [10])

        _ = try await escenario.repositorioSolicitudes.aceptar(
            id: escenario.solicitudes[0].id
        )

        XCTAssertEqual(escenario.estado.publicaciones[0].cantidadDisponible, 0)
        XCTAssertEqual(escenario.estado.publicaciones[0].estado, .reservada)
    }

    func testAceptarSinStockSuficienteNoModificaEstadoNiPublicacion() async throws {
        let escenario = crearEscenarioStock(cantidadesSolicitadas: [11])

        await XCTAssertThrowsErrorAsync {
            _ = try await escenario.repositorioSolicitudes.aceptar(
                id: escenario.solicitudes[0].id
            )
        }

        XCTAssertEqual(escenario.estado.publicaciones[0].cantidadDisponible, 10)
        XCTAssertEqual(escenario.estado.publicaciones[0].estado, .disponible)
        XCTAssertEqual(escenario.estado.solicitudes[0].estado, .pendiente)
    }

    func testAceptacionesAcumuladasCompitenContraStockRestante() async throws {
        let escenario = crearEscenarioStock(cantidadesSolicitadas: [6, 5])

        _ = try await escenario.repositorioSolicitudes.aceptar(
            id: escenario.solicitudes[0].id
        )
        await XCTAssertThrowsErrorAsync {
            _ = try await escenario.repositorioSolicitudes.aceptar(
                id: escenario.solicitudes[1].id
            )
        }

        XCTAssertEqual(escenario.estado.publicaciones[0].cantidadDisponible, 4)
        XCTAssertEqual(
            escenario.estado.solicitudes.first(where: { $0.id == escenario.solicitudes[1].id })?.estado,
            .pendiente
        )
    }

    func testAceptarDosVecesNoDescuentaStockNuevamente() async throws {
        let escenario = crearEscenarioStock(cantidadesSolicitadas: [4])
        let id = escenario.solicitudes[0].id

        _ = try await escenario.repositorioSolicitudes.aceptar(id: id)
        await XCTAssertThrowsErrorAsync {
            _ = try await escenario.repositorioSolicitudes.aceptar(id: id)
        }

        XCTAssertEqual(escenario.estado.publicaciones[0].cantidadDisponible, 6)
        XCTAssertEqual(escenario.estado.solicitudes[0].estado, .aceptada)
    }

    func testRechazarNoModificaStock() async throws {
        let escenario = crearEscenarioStock(cantidadesSolicitadas: [4])

        _ = try await escenario.repositorioSolicitudes.rechazar(
            id: escenario.solicitudes[0].id,
            motivo: "No se puede atender."
        )

        XCTAssertEqual(escenario.estado.publicaciones[0].cantidadDisponible, 10)
        XCTAssertEqual(escenario.estado.publicaciones[0].estado, .disponible)
        XCTAssertEqual(escenario.estado.solicitudes[0].estado, .rechazada)
    }

    func testRepositorioPublicacionesDevuelveStockActualizado() async throws {
        let escenario = crearEscenarioStock(cantidadesSolicitadas: [4])

        _ = try await escenario.repositorioSolicitudes.aceptar(
            id: escenario.solicitudes[0].id
        )
        let publicacion = try await escenario.repositorioPublicaciones.obtenerDetalle(
            id: escenario.publicacion.id
        )

        XCTAssertEqual(publicacion.cantidadDisponible, 6)
        XCTAssertEqual(publicacion.estado, .parcialmenteReservada)
    }

    func testPublicacionAgotadaNoPermiteCrearNuevaSolicitud() async throws {
        let escenario = crearEscenarioStock(cantidadesSolicitadas: [10])

        _ = try await escenario.repositorioSolicitudes.aceptar(
            id: escenario.solicitudes[0].id
        )
        try escenario.almacenSesion.guardar(
            sesionPara(DatosMock.usuarioReceptor)
        )
        let nueva = NuevaSolicitud(
            publicacionId: escenario.publicacion.id,
            cantidad: 1,
            beneficiariosEstimados: 1,
            fechaRecojoPropuesta: Date().addingTimeInterval(3_600),
            mensaje: nil
        )

        await XCTAssertThrowsErrorAsync {
            _ = try await escenario.repositorioSolicitudes.crear(nueva)
        }

        XCTAssertEqual(escenario.estado.solicitudes.count, 1)
        XCTAssertEqual(escenario.estado.publicaciones[0].cantidadDisponible, 0)
    }

    private func crearEscenarioStock(
        cantidadesSolicitadas: [Double]
    ) -> (
        publicacion: PublicacionAlimento,
        solicitudes: [SolicitudDonacion],
        estado: EstadoFoodLinkMock,
        almacenSesion: AlmacenSesionMemoria,
        repositorioSolicitudes: RepositorioSolicitudesMock,
        repositorioPublicaciones: RepositorioPublicacionesMock
    ) {
        let base = DatosMock.publicaciones[0]
        let publicacion = PublicacionAlimento(
            id: UUID(),
            titulo: base.titulo,
            descripcion: base.descripcion,
            categoria: base.categoria,
            cantidadTotal: 10,
            cantidadDisponible: 10,
            unidad: base.unidad,
            fechaVencimiento: base.fechaVencimiento,
            fechaRecojo: base.fechaRecojo,
            donanteId: DatosMock.usuarioDonante.id,
            donanteNombre: base.donanteNombre,
            donanteTipo: base.donanteTipo,
            distrito: base.distrito,
            direccionReferencia: base.direccionReferencia,
            coordenada: base.coordenada,
            distanciaKilometros: base.distanciaKilometros,
            imagenesURL: base.imagenesURL,
            imagenPrincipalDatos: base.imagenPrincipalDatos,
            estado: .disponible,
            calificacion: base.calificacion,
            cantidadResenas: base.cantidadResenas
        )
        let solicitudes = cantidadesSolicitadas.map { cantidad in
            SolicitudDonacion(
                id: UUID(),
                publicacionId: publicacion.id,
                publicacionTitulo: publicacion.titulo,
                solicitanteId: DatosMock.usuarioReceptor.id,
                solicitanteNombre: "Centro comunitario",
                cantidadSolicitada: cantidad,
                unidad: publicacion.unidad,
                beneficiariosEstimados: 2,
                fechaRecojoPropuesta: Date().addingTimeInterval(3_600),
                estado: .pendiente,
                fechaCreacion: Date()
            )
        }
        let estado = EstadoFoodLinkMock(
            publicaciones: [publicacion],
            solicitudes: solicitudes
        )
        let sesion = almacenSesion(usuario: DatosMock.usuarioDonante)
        return (
            publicacion,
            solicitudes,
            estado,
            sesion,
            RepositorioSolicitudesMock(
                estado: estado,
                almacenSesion: sesion
            ),
            RepositorioPublicacionesMock(
                estado: estado,
                almacenSesion: sesion
            )
        )
    }

    private func crearRepositorioConTodosLosEstados(
        usuario: UsuarioResumen
    )
        -> (RepositorioSolicitudesMock, EstadoFoodLinkMock) {
        let publicacion = DatosMock.publicaciones[0]
        let solicitudes = EstadoSolicitud.allCases.map { estado in
            SolicitudDonacion(
                id: UUID(),
                publicacionId: publicacion.id,
                publicacionTitulo: publicacion.titulo,
                solicitanteId: DatosMock.usuarioReceptor.id,
                solicitanteNombre: "Centro comunitario",
                cantidadSolicitada: 2,
                unidad: publicacion.unidad,
                beneficiariosEstimados: 4,
                mensaje: "Mensaje original",
                motivoRechazo: estado == .rechazada ? "Sin disponibilidad" : nil,
                fechaRecojoPropuesta: Date().addingTimeInterval(3_600),
                estado: estado,
                fechaCreacion: Date()
            )
        }
        let estado = EstadoFoodLinkMock(
            publicaciones: [publicacion],
            solicitudes: solicitudes
        )
        return (
            RepositorioSolicitudesMock(
                estado: estado,
                almacenSesion: almacenSesion(usuario: usuario)
            ),
            estado
        )
    }
}

private func XCTAssertThrowsErrorAsync(
    _ expression: () async throws -> Void,
    file: StaticString = #filePath,
    line: UInt = #line
) async {
    do {
        try await expression()
        XCTFail("Se esperaba que la operación lanzara un error.", file: file, line: line)
    } catch {
        XCTAssertNotNil(error as? ErrorAplicacion, file: file, line: line)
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

private final class RepositorioSolicitudesContador: RepositorioSolicitudes {
    private let publicacion: PublicacionAlimento
    private(set) var intentos = 0

    init(publicacion: PublicacionAlimento) {
        self.publicacion = publicacion
    }

    func crear(_ nuevaSolicitud: NuevaSolicitud) async throws -> SolicitudDonacion {
        intentos += 1
        try await Task.sleep(nanoseconds: 100_000_000)
        return SolicitudDonacion(
            id: UUID(),
            publicacionId: publicacion.id,
            publicacionTitulo: publicacion.titulo,
            solicitanteId: DatosMock.usuarioReceptor.id,
            solicitanteNombre: "Receptor actual",
            cantidadSolicitada: nuevaSolicitud.cantidad,
            unidad: publicacion.unidad,
            beneficiariosEstimados: nuevaSolicitud.beneficiariosEstimados,
            fechaRecojoPropuesta: nuevaSolicitud.fechaRecojoPropuesta,
            estado: .pendiente,
            fechaCreacion: Date()
        )
    }

    func listarMias(segmento: SegmentoSolicitudes) async throws -> [SolicitudDonacion] { throw ErrorAplicacion.respuestaInvalida }
    func listarRecibidas(pendientes: Bool) async throws -> [SolicitudDonacion] { throw ErrorAplicacion.respuestaInvalida }
    func cancelar(id: UUID) async throws -> SolicitudDonacion { throw ErrorAplicacion.respuestaInvalida }
    func aceptar(id: UUID) async throws -> SolicitudDonacion { throw ErrorAplicacion.respuestaInvalida }
    func rechazar(id: UUID, motivo: String?) async throws -> SolicitudDonacion { throw ErrorAplicacion.respuestaInvalida }
}
