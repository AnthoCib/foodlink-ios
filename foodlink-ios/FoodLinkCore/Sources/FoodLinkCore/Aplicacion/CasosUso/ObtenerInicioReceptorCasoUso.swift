import Foundation

// MARK: - Inicio receptor

public struct ObtenerInicioReceptorCasoUso {

    private let repositorio:
        any RepositorioPublicaciones

    public init(
        repositorio: any RepositorioPublicaciones
    ) {
        self.repositorio = repositorio
    }

    public func ejecutar()
        async throws -> InicioReceptor {

        try await repositorio
            .obtenerInicioReceptor()
    }
}


// MARK: - Inicio donante

public struct ObtenerInicioDonanteCasoUso {

    private let repositorio:
        any RepositorioPublicaciones

    public init(
        repositorio: any RepositorioPublicaciones
    ) {
        self.repositorio = repositorio
    }

    public func ejecutar()
        async throws -> InicioDonante {

        try await repositorio
            .obtenerInicioDonante()
    }
}


// MARK: - Buscar publicaciones

public struct BuscarPublicacionesCasoUso {

    private let repositorio:
        any RepositorioPublicaciones

    public init(
        repositorio: any RepositorioPublicaciones
    ) {
        self.repositorio = repositorio
    }

    public func ejecutar(
        filtro: FiltroPublicacion
    ) async throws -> [PublicacionAlimento] {

        _ = try Validador.distanciaKilometros(
            filtro.distanciaMaximaKm
        )

        return try await repositorio.buscar(
            filtro: filtro
        )
    }

    public func listarCategorias()
        async throws -> [CategoriaAlimento] {

        try await repositorio
            .listarCategorias()
    }

    public func listarUnidadesMedida() async throws -> [UnidadMedida] {
        try await repositorio.listarUnidadesMedida()
    }
}


// MARK: - Obtener detalle

public struct ObtenerDetallePublicacionCasoUso {

    private let repositorio:
        any RepositorioPublicaciones

    public init(
        repositorio: any RepositorioPublicaciones
    ) {
        self.repositorio = repositorio
    }

    public func ejecutar(
        id: UUID
    ) async throws -> PublicacionAlimento {

        try await repositorio.obtenerDetalle(
            id: id
        )
    }
}


// MARK: - Buscar cercanas

public struct BuscarPublicacionesCercanasCasoUso {

    private let repositorio:
        any RepositorioPublicaciones

    public init(
        repositorio: any RepositorioPublicaciones
    ) {
        self.repositorio = repositorio
    }

    public func ejecutar(
        coordenada: Coordenada,
        radioKm: Double
    ) async throws -> [PublicacionAlimento] {

        _ = try Validador.distanciaKilometros(
            radioKm
        )

        return try await repositorio
            .buscarCercanas(
                coordenada: coordenada,
                radioKm: radioKm
            )
    }
}

