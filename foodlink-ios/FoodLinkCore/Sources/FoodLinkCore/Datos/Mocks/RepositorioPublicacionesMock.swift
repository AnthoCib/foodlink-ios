import Foundation

public final class RepositorioPublicacionesMock:
    RepositorioPublicaciones {

    private let estado: EstadoFoodLinkMock

    public init(
        estado: EstadoFoodLinkMock = EstadoFoodLinkMock()
    ) {
        self.estado = estado
    }

    public func listarCategorias()
        async throws -> [CategoriaAlimento] {

        DatosMock.categorias
    }

    public func buscar(
        filtro: FiltroPublicacion
    ) async throws -> [PublicacionAlimento] {

        estado.publicaciones.filter { publicacion in

            let coincideTexto =
                filtro.texto.isEmpty
                || publicacion.titulo
                    .localizedCaseInsensitiveContains(
                        filtro.texto
                    )
                || publicacion.descripcion
                    .localizedCaseInsensitiveContains(
                        filtro.texto
                    )

            let coincideCategoria =
                filtro.categoriaId == nil
                || publicacion.categoria.id
                    == filtro.categoriaId

            let coincideDistancia =
                (publicacion.distanciaKilometros ?? 0)
                <= filtro.distanciaMaximaKm

            let coincideTipo =
                filtro.tipoDonante == nil
                || publicacion.donanteTipo
                    == filtro.tipoDonante

            let coincideDistrito =
                filtro.distrito == nil
                || publicacion.distrito
                    == filtro.distrito

            return coincideTexto
                && coincideCategoria
                && coincideDistancia
                && coincideTipo
                && coincideDistrito
        }
    }

    public func buscarCercanas(
        coordenada: Coordenada,
        radioKm: Double
    ) async throws -> [PublicacionAlimento] {

        estado.publicaciones.filter {
            ($0.distanciaKilometros ?? 0) <= radioKm
        }
    }

    public func obtenerDetalle(
        id: UUID
    ) async throws -> PublicacionAlimento {

        guard let publicacion =
                estado.publicaciones.first(
                    where: { $0.id == id }
                )
        else {
            throw ErrorAplicacion.noEncontrado(
                "No se encontró la publicación."
            )
        }

        return publicacion
    }

    public func publicar(
        _ nuevaPublicacion: NuevaPublicacion
    ) async throws -> PublicacionAlimento {

        guard let categoria = DatosMock.categorias.first(
            where: { $0.id == nuevaPublicacion.categoriaId }
        ) else {
            throw ErrorAplicacion.validacion(
                "La categorÃ­a seleccionada no existe."
            )
        }

        let creada = PublicacionAlimento(
            id: UUID(),
            titulo: nuevaPublicacion.titulo,
            descripcion: nuevaPublicacion.descripcion,
            categoria: categoria,
            cantidadTotal: nuevaPublicacion.cantidad,
            cantidadDisponible: nuevaPublicacion.cantidad,
            unidad: nuevaPublicacion.unidad,
            fechaVencimiento:
                nuevaPublicacion.fechaVencimiento,
            fechaRecojo:
                nuevaPublicacion.fechaRecojo,
            donanteNombre: "Donante actual",
            donanteTipo: "Persona",
            distrito: "Ventanilla",
            direccionReferencia:
                nuevaPublicacion.direccion,
            coordenada:
                nuevaPublicacion.coordenada,
            distanciaKilometros: 0,
            imagenPrincipalDatos: nuevaPublicacion.imagenes.first,
            estado: .disponible
        )

        estado.publicaciones.insert(
            creada,
            at: 0
        )

        print(
            "✅ Publicaciones: \(estado.publicaciones.count)"
        )

        return creada
    }

    public func obtenerInicioReceptor()
        async throws -> InicioReceptor {

        return InicioReceptor(
            impacto: ResumenImpacto(
                donaciones: 12,
                kilogramos: 128,
                personasBeneficiadas: 240
            ),
            publicacionesCercanas:
                estado.publicaciones,
            categorias:
                DatosMock.categorias
        )
    }

    public func obtenerInicioDonante()
        async throws -> InicioDonante {

        let solicitudesPendientes =
            estado.solicitudes.filter {
                $0.estado == .pendiente
            }.count

        return InicioDonante(
            impacto: ResumenImpacto(
                donaciones: 24,
                kilogramos: 356,
                personasBeneficiadas: 1248
            ),
            donacionesRecientes:
                estado.publicaciones,
            solicitudesPendientes:
                solicitudesPendientes
        )
    }
}
