public enum EstadoCarga<Contenido> {
    case inactivo
    case cargando
    case exito(Contenido)
    case error(String)
}

public enum EstadoOperacion {
    case inactivo
    case procesando
    case completado(String)
    case error(String)
}
