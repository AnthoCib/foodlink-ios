import Foundation

public struct PublicarAlimentoCasoUso {

    private let repositorio: any RepositorioPublicaciones

    public init(
        repositorio: any RepositorioPublicaciones
    ) {
        self.repositorio = repositorio
    }

    public func ejecutar(
        _ publicacion: NuevaPublicacion
    ) async throws -> PublicacionAlimento {

        _ = try Validador.longitud(
            publicacion.titulo,
            campo: "título",
            minimo: 3,
            maximo: 80
        )

        _ = try Validador.longitud(
            publicacion.descripcion,
            campo: "descripción",
            minimo: 10,
            maximo: 500
        )

        _ = try Validador.cantidad(
            publicacion.cantidad
        )

        _ = try Validador.textoNoVacio(
            publicacion.unidad,
            campo: "unidad"
        )

        _ = try Validador.fechaFutura(
            publicacion.fechaVencimiento,
            campo: "La fecha de vencimiento"
        )

        _ = try Validador.fechaFutura(
            publicacion.fechaRecojo,
            campo: "La fecha de recojo"
        )

        _ = try Validador.longitud(
            publicacion.direccion,
            campo: "dirección",
            minimo: 5,
            maximo: 160
        )

        // Las imágenes son opcionales temporalmente para el MVP.
        // Cuando implementemos la selección de imágenes,
        // volveremos a exigir al menos una.

        guard publicacion.imagenes.count <= 4 else {
            throw ErrorAplicacion.validacion(
                "Puedes agregar como máximo 4 imágenes."
            )
        }

        for imagen in publicacion.imagenes {

            guard imagen.count <= 5 * 1024 * 1024 else {
                throw ErrorAplicacion.validacion(
                    "Cada imagen debe pesar como máximo 5 MB."
                )
            }
        }

        return try await repositorio.publicar(
            publicacion
        )
    }
}
