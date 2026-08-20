import XCTest
@testable import FoodLinkCore

final class CancelacionSolicitudesTests: XCTestCase {
    func testCancelarSolicitudPropiaPendienteCambiaEstadoACancelada() async throws {
        let contexto = crearContexto()

        let resultado = try await contexto.receptor.cancelar(id: contexto.solicitudA.id)

        XCTAssertEqual(resultado.estado, .cancelada)
        XCTAssertEqual(contexto.estado.solicitudes.first?.estado, .cancelada)
    }

    func testCancelarSolicitudPendienteNoModificaStock() async throws {
        let contexto = crearContexto()

        _ = try await contexto.receptor.cancelar(id: contexto.solicitudA.id)

        XCTAssertEqual(contexto.estado.publicaciones.first?.cantidadDisponible, 10)
    }

    func testReceptorAjenoNoPuedeCancelar() async throws {
        let contexto = crearContexto()
        let repositorioAjeno = repositorio(
            estado: contexto.estado,
            usuario: DatosMock.usuarioReceptorAlterno
        )

        await XCTAssertErrorAplicacion(.prohibido) {
            _ = try await repositorioAjeno.cancelar(id: contexto.solicitudA.id)
        }

        XCTAssertEqual(contexto.estado.solicitudes.first?.estado, .pendiente)
        XCTAssertEqual(contexto.estado.publicaciones.first?.cantidadDisponible, 10)
    }

    func testSolicitudAceptadaNoPuedeCancelarseNiLiberarStock() async throws {
        let contexto = crearContexto()
        let donante = repositorio(estado: contexto.estado, usuario: DatosMock.usuarioDonante)
        _ = try await donante.aceptar(id: contexto.solicitudA.id)

        await XCTAssertLanzaError {
            _ = try await contexto.receptor.cancelar(id: contexto.solicitudA.id)
        }

        XCTAssertEqual(contexto.estado.solicitudes.first?.estado, .aceptada)
        XCTAssertEqual(contexto.estado.publicaciones.first?.cantidadDisponible, 6)
    }

    func testSolicitudRechazadaNoPuedeCancelarse() async throws {
        let contexto = crearContexto()
        let donante = repositorio(estado: contexto.estado, usuario: DatosMock.usuarioDonante)
        _ = try await donante.rechazar(id: contexto.solicitudA.id, motivo: nil)

        await XCTAssertLanzaError {
            _ = try await contexto.receptor.cancelar(id: contexto.solicitudA.id)
        }

        XCTAssertEqual(contexto.estado.solicitudes.first?.estado, .rechazada)
        XCTAssertEqual(contexto.estado.publicaciones.first?.cantidadDisponible, 10)
    }

    func testDobleCancelacionFallaSinCambiosAdicionales() async throws {
        let contexto = crearContexto()
        _ = try await contexto.receptor.cancelar(id: contexto.solicitudA.id)

        await XCTAssertLanzaError {
            _ = try await contexto.receptor.cancelar(id: contexto.solicitudA.id)
        }

        XCTAssertEqual(contexto.estado.solicitudes.first?.estado, .cancelada)
        XCTAssertEqual(contexto.estado.publicaciones.first?.cantidadDisponible, 10)
    }

    func testMisSolicitudesIncluyeCanceladaEnSegmentoCanceladas() async throws {
        let contexto = crearContexto()
        _ = try await contexto.receptor.cancelar(id: contexto.solicitudA.id)

        let pendientes = try await contexto.receptor.listarMias(segmento: .activas)
        let canceladas = try await contexto.receptor.listarMias(segmento: .canceladas)

        XCTAssertFalse(pendientes.contains { $0.id == contexto.solicitudA.id })
        XCTAssertEqual(canceladas.first { $0.id == contexto.solicitudA.id }?.estado, .cancelada)
    }

    func testCancelarSolicitudNoModificaSolicitudDeOtroReceptor() async throws {
        let solicitudB = solicitud(
            receptor: DatosMock.usuarioReceptorAlterno,
            publicacion: publicacion(stock: 10)
        )
        let contexto = crearContexto(solicitudesAdicionales: [solicitudB])

        _ = try await contexto.receptor.cancelar(id: contexto.solicitudA.id)

        XCTAssertEqual(
            contexto.estado.solicitudes.first { $0.id == solicitudB.id }?.estado,
            .pendiente
        )
    }

    func testAceptarContinuaReservandoStock() async throws {
        let contexto = crearContexto()
        let donante = repositorio(estado: contexto.estado, usuario: DatosMock.usuarioDonante)

        let resultado = try await donante.aceptar(id: contexto.solicitudA.id)

        XCTAssertEqual(resultado.estado, .aceptada)
        XCTAssertEqual(contexto.estado.publicaciones.first?.cantidadDisponible, 6)
    }

    func testDonanteNoPuedeCancelar() async throws {
        let contexto = crearContexto()
        let donante = repositorio(estado: contexto.estado, usuario: DatosMock.usuarioDonante)

        await XCTAssertErrorAplicacion(.prohibido) {
            _ = try await donante.cancelar(id: contexto.solicitudA.id)
        }

        XCTAssertEqual(contexto.estado.solicitudes.first?.estado, .pendiente)
        XCTAssertEqual(contexto.estado.publicaciones.first?.cantidadDisponible, 10)
    }
}

private struct ContextoCancelacion {
    let receptor: RepositorioSolicitudesMock
    let estado: EstadoFoodLinkMock
    let solicitudA: SolicitudDonacion
}

private func crearContexto(
    solicitudesAdicionales: [SolicitudDonacion] = []
) -> ContextoCancelacion {
    let publicacion = publicacion(stock: 10)
    let solicitudA = solicitud(
        receptor: DatosMock.usuarioReceptor,
        publicacion: publicacion
    )
    let estado = EstadoFoodLinkMock(
        publicaciones: [publicacion],
        solicitudes: [solicitudA] + solicitudesAdicionales
    )
    return ContextoCancelacion(
        receptor: repositorio(estado: estado, usuario: DatosMock.usuarioReceptor),
        estado: estado,
        solicitudA: solicitudA
    )
}

private func repositorio(
    estado: EstadoFoodLinkMock,
    usuario: UsuarioResumen
) -> RepositorioSolicitudesMock {
    RepositorioSolicitudesMock(
        estado: estado,
        almacenSesion: AlmacenSesionMemoria(
            sesionInicial: SesionUsuario(
                accessToken: "test",
                refreshToken: "test",
                usuario: usuario
            )
        )
    )
}

private func publicacion(stock: Double) -> PublicacionAlimento {
    let base = DatosMock.publicaciones[0]
    return PublicacionAlimento(
        id: base.id,
        titulo: base.titulo,
        descripcion: base.descripcion,
        categoria: base.categoria,
        cantidadTotal: 10,
        cantidadDisponible: stock,
        unidad: "kg",
        fechaVencimiento: base.fechaVencimiento,
        fechaRecojo: base.fechaRecojo,
        donanteId: DatosMock.usuarioDonante.id,
        donanteNombre: DatosMock.usuarioDonante.nombre,
        donanteTipo: base.donanteTipo,
        distrito: base.distrito,
        direccionReferencia: base.direccionReferencia,
        coordenada: base.coordenada,
        estado: .disponible
    )
}

private func solicitud(
    receptor: UsuarioResumen,
    publicacion: PublicacionAlimento
) -> SolicitudDonacion {
    SolicitudDonacion(
        id: UUID(),
        publicacionId: publicacion.id,
        publicacionTitulo: publicacion.titulo,
        solicitanteId: receptor.id,
        solicitanteNombre: receptor.nombre,
        cantidadSolicitada: 4,
        unidad: publicacion.unidad,
        beneficiariosEstimados: 2,
        fechaRecojoPropuesta: Date().addingTimeInterval(3_600),
        estado: .pendiente,
        fechaCreacion: Date()
    )
}

private func XCTAssertLanzaError(
    _ expresion: () async throws -> Void,
    file: StaticString = #filePath,
    line: UInt = #line
) async {
    do {
        try await expresion()
        XCTFail("Se esperaba un error.", file: file, line: line)
    } catch {
        XCTAssertNotNil(error as? ErrorAplicacion, file: file, line: line)
    }
}

private func XCTAssertErrorAplicacion(
    _ esperado: ErrorAplicacion,
    _ expresion: () async throws -> Void,
    file: StaticString = #filePath,
    line: UInt = #line
) async {
    do {
        try await expresion()
        XCTFail("Se esperaba un error.", file: file, line: line)
    } catch {
        XCTAssertEqual(error as? ErrorAplicacion, esperado, file: file, line: line)
    }
}
