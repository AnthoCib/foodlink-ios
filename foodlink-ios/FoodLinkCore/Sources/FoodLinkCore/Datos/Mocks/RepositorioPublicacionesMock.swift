import Foundation

public final class RepositorioPublicacionesMock:
    RepositorioPublicaciones {

    private let estado: EstadoFoodLinkMock
    private let almacenSesion: any AlmacenSesion

    public init(
        estado: EstadoFoodLinkMock = EstadoFoodLinkMock(),
        almacenSesion: any AlmacenSesion
    ) {
        self.estado = estado
        self.almacenSesion = almacenSesion
    }

    public func listarCategorias()
        async throws -> [CategoriaAlimento] {

        DatosMock.categorias
    }

    public func listarUnidadesMedida() async throws -> [UnidadMedida] {
        DatosMock.unidades.enumerated().map { index, nombre in
            UnidadMedida(
                id: UUID(uuidString: String(format: "30000000-0000-0000-0000-%012d", index + 1))!,
                codigo: nombre.uppercased(),
                nombre: nombre,
                tipo: "CANTIDAD"
            )
        }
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
        let usuario = try usuarioActual(rol: .donante)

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
            donanteId: usuario.id,
            donanteNombre: usuario.nombre,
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

        estado.actualizar { publicaciones, _ in
            publicaciones.insert(creada, at: 0)
        }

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
        let usuario = try usuarioActual(rol: .donante)

        return estado.actualizar { publicaciones, solicitudes in
            let propias = publicaciones.filter { $0.donanteId == usuario.id }
            let idsPropias = Set(propias.map(\.id))
            let pendientes = solicitudes.filter {
                idsPropias.contains($0.publicacionId) && $0.estado == .pendiente
            }.count

            return InicioDonante(
                impacto: ResumenImpacto(
                    donaciones: propias.filter { $0.estado == .entregada }.count,
                    kilogramos: propias.reduce(0) {
                        $0 + ($1.cantidadTotal - $1.cantidadDisponible)
                    },
                    personasBeneficiadas: 0
                ),
                donacionesRecientes: propias,
                solicitudesPendientes: pendientes
            )
        }
    }

    private func usuarioActual(rol: RolUsuario) throws -> UsuarioResumen {
        guard let usuario = try almacenSesion.obtener()?.usuario else {
            throw ErrorAplicacion.noAutorizado
        }
        guard usuario.rol == rol else {
            throw ErrorAplicacion.prohibido
        }
        return usuario
    }
}
