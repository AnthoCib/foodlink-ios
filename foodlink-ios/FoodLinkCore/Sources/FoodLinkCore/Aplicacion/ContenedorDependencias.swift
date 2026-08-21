import Foundation

public final class ContenedorDependencias {

    // MARK: - Almacenamiento

    public let almacenSesion: any AlmacenSesion
    public let preferencias: any AlmacenPreferencias

    // MARK: - Repositorios

    public let autenticacion: any RepositorioAutenticacion
    public let publicaciones: any RepositorioPublicaciones
    public let solicitudes: any RepositorioSolicitudes
    public let notificaciones: any RepositorioNotificaciones
    public let perfil: any RepositorioPerfil

    // MARK: - Init

    public init(
        almacenSesion: any AlmacenSesion,
        preferencias: any AlmacenPreferencias,
        autenticacion: any RepositorioAutenticacion,
        publicaciones: any RepositorioPublicaciones,
        solicitudes: any RepositorioSolicitudes,
        notificaciones: any RepositorioNotificaciones,
        perfil: any RepositorioPerfil
    ) {
        self.almacenSesion = almacenSesion
        self.preferencias = preferencias
        self.autenticacion = autenticacion
        self.publicaciones = publicaciones
        self.solicitudes = solicitudes
        self.notificaciones = notificaciones
        self.perfil = perfil
    }
}

// MARK: - Construcción MOCK

public extension ContenedorDependencias {

    /// Para tests, previews o ejecución independiente de FoodLinkCore.
    static func mocks(
        onboardingCompletado: Bool = true
    ) -> ContenedorDependencias {

        let almacenSesion =
            AlmacenSesionMemoria()

        let preferencias =
            AlmacenPreferenciasMemoria(
                onboardingCompletado:
                    onboardingCompletado
            )

        let estadoMock =
            EstadoFoodLinkMock()

        return mocks(
            almacenSesion: almacenSesion,
            preferencias: preferencias,
            estadoMock: estadoMock
        )
    }

    /// Esta versión es la que debe usar FoodLinkApp.
    ///
    /// IMPORTANTE:
    /// publicaciones y solicitudes comparten
    /// exactamente el mismo EstadoFoodLinkMock.
    static func mocks(
        almacenSesion: any AlmacenSesion,
        preferencias: any AlmacenPreferencias,
        estadoMock: EstadoFoodLinkMock = EstadoFoodLinkMock()
    ) -> ContenedorDependencias {

        let repoAutenticacion =
            RepositorioAutenticacionMock()

        let repoPublicaciones =
            RepositorioPublicacionesMock(
                estado: estadoMock,
                almacenSesion: almacenSesion
            )

        let repoSolicitudes =
            RepositorioSolicitudesMock(
                estado: estadoMock,
                almacenSesion: almacenSesion
            )

        let repoNotificaciones =
            RepositorioNotificacionesMock()

        let repoPerfil =
            RepositorioPerfilMock()

        return ContenedorDependencias(
            almacenSesion: almacenSesion,
            preferencias: preferencias,
            autenticacion: repoAutenticacion,
            publicaciones: repoPublicaciones,
            solicitudes: repoSolicitudes,
            notificaciones: repoNotificaciones,
            perfil: repoPerfil
        )
    }
}

// MARK: - Construcción REMOTA

public extension ContenedorDependencias {

    /// Versión auxiliar para tests.
    static func remoto(
        urlBase: URL
    ) -> ContenedorDependencias {

        let almacenSesion =
            AlmacenSesionMemoria()

        let preferencias =
            AlmacenPreferenciasMemoria()

        return remoto(
            urlBase: urlBase,
            almacenSesion: almacenSesion,
            preferencias: preferencias
        )
    }

    /// Versión usada por FoodLinkApp
    /// cuando cambiemos de .mock a .remote.
    static func remoto(
        urlBase: URL,
        almacenSesion: any AlmacenSesion,
        preferencias: any AlmacenPreferencias
    ) -> ContenedorDependencias {

        let cliente =
            ClienteURLSession(
                configuracion:
                    ConfiguracionAPI(
                        urlBase: urlBase
                    ),
                almacenSesion:
                    almacenSesion
            )

        let repoAutenticacion =
            RepositorioAutenticacionRemoto(
                cliente: cliente
            )

        let repoPublicaciones =
            RepositorioPublicacionesRemoto(
                cliente: cliente
            )

        let repoSolicitudes =
            RepositorioSolicitudesRemoto(
                cliente: cliente
            )

        let repoNotificaciones =
            RepositorioNotificacionesRemoto(
                cliente: cliente
            )

        let repoPerfil =
            RepositorioPerfilRemoto(
                cliente: cliente
            )

        return ContenedorDependencias(
            almacenSesion: almacenSesion,
            preferencias: preferencias,
            autenticacion: repoAutenticacion,
            publicaciones: repoPublicaciones,
            solicitudes: repoSolicitudes,
            notificaciones: repoNotificaciones,
            perfil: repoPerfil
        )
    }
}

// MARK: - ViewModels

public extension ContenedorDependencias {

    // MARK: Acceso

    @MainActor
    func crearSplashViewModel()
        -> SplashViewModel {

        SplashViewModel(
            casoUso:
                ResolverRutaInicialCasoUso(
                    almacenSesion:
                        almacenSesion,
                    preferencias:
                        preferencias
                )
        )
    }

    @MainActor
    func crearOnboardingViewModel()
        -> OnboardingViewModel {

        OnboardingViewModel(
            preferencias: preferencias
        )
    }

    @MainActor
    func crearInicioSesionViewModel()
        -> InicioSesionViewModel {

        InicioSesionViewModel(
            casoUso:
                IniciarSesionCasoUso(
                    repositorio:
                        autenticacion,
                    almacenSesion:
                        almacenSesion
                )
        )
    }

    // MARK: Receptor

    @MainActor
    func crearInicioReceptorViewModel()
        -> InicioReceptorViewModel {

        InicioReceptorViewModel(
            casoUso:
                ObtenerInicioReceptorCasoUso(
                    repositorio:
                        publicaciones
                )
        )
    }

    @MainActor
    func crearExplorarViewModel()
        -> ExplorarViewModel {

        ExplorarViewModel(
            casoUso:
                BuscarPublicacionesCasoUso(
                    repositorio:
                        publicaciones
                )
        )
    }

    @MainActor
    func crearDetalleAlimentoViewModel(
        id: UUID
    ) -> DetalleAlimentoViewModel {

        DetalleAlimentoViewModel(
            publicacionId: id,
            casoUso:
                ObtenerDetallePublicacionCasoUso(
                    repositorio:
                        publicaciones
                )
        )
    }

    @MainActor
    func crearMapaViewModel()
        -> MapaViewModel {

        MapaViewModel(
            casoUso:
                BuscarPublicacionesCercanasCasoUso(
                    repositorio:
                        publicaciones
                )
        )
    }

    @MainActor
    func crearSolicitarDonacionViewModel(
        publicacion: PublicacionAlimento
    ) -> SolicitarDonacionViewModel {

        SolicitarDonacionViewModel(
            publicacion: publicacion,
            casoUso:
                CrearSolicitudCasoUso(
                    repositorio:
                        solicitudes
                )
        )
    }

    @MainActor
    func crearMisSolicitudesViewModel()
        -> MisSolicitudesViewModel {

        MisSolicitudesViewModel(
            casoUso:
                ListarMisSolicitudesCasoUso(
                    repositorio:
                        solicitudes
                ),
            cancelarCasoUso:
                CancelarSolicitudCasoUso(
                    repositorio:
                        solicitudes
                )
        )
    }

    // MARK: Donante

    @MainActor
    func crearInicioDonanteViewModel()
        -> InicioDonanteViewModel {

        InicioDonanteViewModel(
            casoUso:
                ObtenerInicioDonanteCasoUso(
                    repositorio:
                        publicaciones
                )
        )
    }

    @MainActor
    func crearPublicarAlimentoViewModel()
        -> PublicarAlimentoViewModel {

        PublicarAlimentoViewModel(
            casoUso:
                PublicarAlimentoCasoUso(
                    repositorio:
                        publicaciones
                ),
            repositorio: publicaciones
        )
    }

    @MainActor
    func crearSolicitudesRecibidasViewModel()
        -> SolicitudesRecibidasViewModel {

        SolicitudesRecibidasViewModel(

            listarCasoUso:
                ListarSolicitudesRecibidasCasoUso(
                    repositorio:
                        solicitudes
                ),

            responderCasoUso:
                ResponderSolicitudCasoUso(
                    repositorio:
                        solicitudes
                )
        )
    }

    // MARK: Complementarios

    @MainActor
    func crearNotificacionesViewModel()
        -> NotificacionesViewModel {

        NotificacionesViewModel(

            listarCasoUso:
                ListarNotificacionesCasoUso(
                    repositorio:
                        notificaciones
                ),

            marcarCasoUso:
                MarcarNotificacionLeidaCasoUso(
                    repositorio:
                        notificaciones
                )
        )
    }

    @MainActor
    func crearPerfilViewModel()
        -> PerfilViewModel {

        PerfilViewModel(

            obtenerCasoUso:
                ObtenerPerfilCasoUso(
                    repositorio:
                        perfil
                ),

            actualizarCasoUso:
                ActualizarPerfilCasoUso(
                    repositorio:
                        perfil
                )
        )
    }
}
