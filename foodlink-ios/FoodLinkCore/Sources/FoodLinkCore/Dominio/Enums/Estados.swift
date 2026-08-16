public enum EstadoPublicacion: String, Codable, CaseIterable {
    case borrador = "BORRADOR"
    case pendienteRevision = "PENDIENTE_REVISION"
    case aprobada = "APROBADA"
    case disponible = "DISPONIBLE"
    case parcialmenteReservada = "PARCIALMENTE_RESERVADA"
    case reservada = "RESERVADA"
    case entregada = "ENTREGADA"
    case vencida = "VENCIDA"
    case cancelada = "CANCELADA"
    case rechazada = "RECHAZADA"
    case bloqueada = "BLOQUEADA"
}

public enum EstadoSolicitud: String, Codable, CaseIterable {
    case pendiente = "PENDIENTE"
    case aceptada = "ACEPTADA"
    case rechazada = "RECHAZADA"
    case cancelada = "CANCELADA"
    case expirada = "EXPIRADA"
}

public enum EstadoEntrega: String, Codable, CaseIterable {
    case pendiente = "PENDIENTE"
    case enProceso = "EN_PROCESO"
    case confirmadaDonante = "CONFIRMADA_DONANTE"
    case confirmadaReceptor = "CONFIRMADA_RECEPTOR"
    case completada = "COMPLETADA"
    case observada = "OBSERVADA"
    case cancelada = "CANCELADA"
}

public enum EstadoNotificacion: String, Codable {
    case noLeida = "NO_LEIDA"
    case leida = "LEIDA"
}

public enum SegmentoSolicitudes: String, CaseIterable {
    case activas = "Activas"
    case completadas = "Completadas"
    case canceladas = "Canceladas"
}

public enum FiltroNotificacion: String, CaseIterable {
    case todas = "Todas"
    case solicitudes = "Solicitudes"
    case donaciones = "Donaciones"
    case sistema = "Sistema"
}
