import Foundation

public final class EstadoFoodLinkMock {

    private let lock = NSLock()
    private var publicacionesAlmacenadas: [PublicacionAlimento]
    private var solicitudesAlmacenadas: [SolicitudDonacion]

    public var publicaciones: [PublicacionAlimento] {
        get { lock.withLock { publicacionesAlmacenadas } }
        set { lock.withLock { publicacionesAlmacenadas = newValue } }
    }

    public var solicitudes: [SolicitudDonacion] {
        get { lock.withLock { solicitudesAlmacenadas } }
        set { lock.withLock { solicitudesAlmacenadas = newValue } }
    }

    public init(
        publicaciones: [PublicacionAlimento] = DatosMock.publicaciones,
        solicitudes: [SolicitudDonacion] = DatosMock.solicitudes
    ) {
        self.publicacionesAlmacenadas = publicaciones
        self.solicitudesAlmacenadas = solicitudes
    }

    func actualizar<T>(
        _ operacion: (
            inout [PublicacionAlimento],
            inout [SolicitudDonacion]
        ) throws -> T
    ) rethrows -> T {
        try lock.withLock {
            try operacion(
                &publicacionesAlmacenadas,
                &solicitudesAlmacenadas
            )
        }
    }
}
