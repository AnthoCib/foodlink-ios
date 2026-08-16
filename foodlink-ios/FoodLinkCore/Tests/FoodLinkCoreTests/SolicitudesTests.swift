import XCTest
@testable import FoodLinkCore

final class SolicitudesTests: XCTestCase {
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

    func testAceptarSolicitudActualizaEstadoCompartido() async throws {
        let estado = EstadoFoodLinkMock()
        let repositorio = RepositorioSolicitudesMock(estado: estado)
        let pendiente = try XCTUnwrap(
            estado.solicitudes.first(where: { $0.estado == .pendiente })
        )
        let casoUso = ResponderSolicitudCasoUso(repositorio: repositorio)

        let aceptada = try await casoUso.aceptar(id: pendiente.id)

        XCTAssertEqual(aceptada.estado, .aceptada)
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
    }
}
