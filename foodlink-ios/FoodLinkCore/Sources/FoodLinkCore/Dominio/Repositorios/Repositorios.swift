import Foundation

public protocol RepositorioAutenticacion {
    func iniciarSesion(identificador: String, contrasena: String) async throws -> SesionUsuario
    func cerrarSesion() async throws
}

public protocol RepositorioPublicaciones {
    func listarCategorias() async throws -> [CategoriaAlimento]
    func listarUnidadesMedida() async throws -> [UnidadMedida]
    func buscar(filtro: FiltroPublicacion) async throws -> [PublicacionAlimento]
    func buscarCercanas(coordenada: Coordenada, radioKm: Double) async throws -> [PublicacionAlimento]
    func obtenerDetalle(id: UUID) async throws -> PublicacionAlimento
    func publicar(_ nuevaPublicacion: NuevaPublicacion) async throws -> PublicacionAlimento
    func obtenerInicioReceptor() async throws -> InicioReceptor
    func obtenerInicioDonante() async throws -> InicioDonante
}

public protocol RepositorioSolicitudes {
    func crear(_ nuevaSolicitud: NuevaSolicitud) async throws -> SolicitudDonacion
    func listarMias(segmento: SegmentoSolicitudes) async throws -> [SolicitudDonacion]
    func listarRecibidas(pendientes: Bool) async throws -> [SolicitudDonacion]
    func cancelar(id: UUID) async throws -> SolicitudDonacion
    func aceptar(id: UUID) async throws -> SolicitudDonacion
    func rechazar(id: UUID, motivo: String?) async throws -> SolicitudDonacion
}

public protocol RepositorioNotificaciones {
    func listar(filtro: FiltroNotificacion) async throws -> [Notificacion]
    func marcarLeida(id: UUID) async throws
}

public protocol RepositorioPerfil {
    func obtenerPerfil() async throws -> PerfilUsuario
    func actualizarPerfil(_ perfil: PerfilUsuario) async throws -> PerfilUsuario
}

public protocol AlmacenSesion: AnyObject {
    func guardar(_ sesion: SesionUsuario) throws
    func obtener() throws -> SesionUsuario?
    func limpiar() throws
}

public protocol AlmacenPreferencias: AnyObject {
    var onboardingCompletado: Bool { get set }
}
