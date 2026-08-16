import Foundation

public final class EstadoFoodLinkMock {

    public var publicaciones: [PublicacionAlimento]
    public var solicitudes: [SolicitudDonacion]

    public init(
        publicaciones: [PublicacionAlimento] = DatosMock.publicaciones,
        solicitudes: [SolicitudDonacion] = DatosMock.solicitudes
    ) {
        self.publicaciones = publicaciones
        self.solicitudes = solicitudes
    }
}
