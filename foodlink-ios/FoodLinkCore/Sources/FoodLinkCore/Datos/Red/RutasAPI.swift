public enum RutasAPI {
    // Cambia estas rutas si Swagger/OpenAPI usa nombres diferentes.
    public static let iniciarSesion = "/api/v1/autenticacion/login"
    public static let cerrarSesion = "/api/v1/autenticacion/logout"
    public static let categorias = "/api/v1/catalogos/categorias"
    public static let publicaciones = "/api/v1/publicaciones"
    public static let publicacionesCercanas = "/api/v1/publicaciones/cercanas"
    public static let inicioReceptor = "/api/v1/inicio/receptor"
    public static let inicioDonante = "/api/v1/inicio/donante"
    public static let misSolicitudes = "/api/v1/solicitudes/mias"
    public static let solicitudesRecibidas = "/api/v1/solicitudes/recibidas"
    public static let notificaciones = "/api/v1/notificaciones"
    public static let perfil = "/api/v1/usuarios/me"

    public static func detallePublicacion(_ id: String) -> String {
        "\(publicaciones)/\(id)"
    }

    public static func solicitarPublicacion(_ id: String) -> String {
        "\(publicaciones)/\(id)/solicitudes"
    }

    public static func aceptarSolicitud(_ id: String) -> String {
        "/api/v1/solicitudes/\(id)/aceptar"
    }

    public static func rechazarSolicitud(_ id: String) -> String {
        "/api/v1/solicitudes/\(id)/rechazar"
    }

    public static func leerNotificacion(_ id: String) -> String {
        "\(notificaciones)/\(id)/leer"
    }
}
