import XCTest
@testable import FoodLinkCore

final class SolicitudesTests: XCTestCase {
    func testPendientesReceptorContieneUnicamentePendiente() async throws {
        let (repositorio, _) = crearRepositorioConTodosLosEstados()

        let resultado = try await repositorio.listarMias(segmento: .activas)

        XCTAssertFalse(resultado.isEmpty)
        XCTAssertTrue(resultado.allSatisfy { $0.estado == .pendiente })
    }

    func testAceptadasContieneUnicamenteAceptada() async throws {
        let (repositorio, _) = crearRepositorioConTodosLosEstados()

        let resultado = try await repositorio.listarMias(segmento: .completadas)

        XCTAssertFalse(resultado.isEmpty)
        XCTAssertTrue(resultado.allSatisfy { $0.estado == .aceptada })
    }

    func testCanceladasAgrupaRechazadaCanceladaYExpirada() async throws {
        let (repositorio, _) = crearRepositorioConTodosLosEstados()

        let resultado = try await repositorio.listarMias(segmento: .canceladas)

        XCTAssertEqual(Set(resultado.map(\.estado)), [.rechazada, .cancelada, .expirada])
    }

    func testPendientesDonanteContieneUnicamentePendiente() async throws {
        let (repositorio, _) = crearRepositorioConTodosLosEstados()

        let resultado = try await repositorio.listarRecibidas(pendientes: true)

        XCTAssertFalse(resultado.isEmpty)
        XCTAssertTrue(resultado.allSatisfy { $0.estado == .pendiente })
    }

    func testRespondidasDonanteNoContienePendiente() async throws {
        let (repositorio, _) = crearRepositorioConTodosLosEstados()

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
        let repositorio = RepositorioSolicitudesMock(estado: estado)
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
                )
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
                )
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
                )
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
        let repositorio = RepositorioSolicitudesMock(estado: estado)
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
        let repositorio = RepositorioSolicitudesMock(estado: estado)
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
        let repositorio = RepositorioSolicitudesMock(estado: estado)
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
        let repositorio = RepositorioSolicitudesMock(estado: estado)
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
        let recibidas = try await listarDonante.ejecutar(pendientes: true)

        XCTAssertEqual(recibidas.first?.id, creada.id)

        _ = try await ResponderSolicitudCasoUso(repositorio: repositorio)
            .aceptar(id: creada.id)

        let visibles = try await listarReceptor.ejecutar(segmento: .completadas)
        XCTAssertEqual(visibles.first?.id, creada.id)
        XCTAssertEqual(visibles.first?.estado, .aceptada)
    }

    func testNoPermiteResolverNuevamenteUnaSolicitudResuelta() async throws {
        let estado = EstadoFoodLinkMock()
        let repositorio = RepositorioSolicitudesMock(estado: estado)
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

    private func crearRepositorioConTodosLosEstados()
        -> (RepositorioSolicitudesMock, EstadoFoodLinkMock) {
        let publicacion = DatosMock.publicaciones[0]
        let solicitudes = EstadoSolicitud.allCases.map { estado in
            SolicitudDonacion(
                id: UUID(),
                publicacionId: publicacion.id,
                publicacionTitulo: publicacion.titulo,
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
        return (RepositorioSolicitudesMock(estado: estado), estado)
    }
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
    func aceptar(id: UUID) async throws -> SolicitudDonacion { throw ErrorAplicacion.respuestaInvalida }
    func rechazar(id: UUID, motivo: String?) async throws -> SolicitudDonacion { throw ErrorAplicacion.respuestaInvalida }
}
