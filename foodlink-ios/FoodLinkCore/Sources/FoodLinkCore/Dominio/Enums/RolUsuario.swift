public enum RolUsuario: String, Codable, CaseIterable {
    case donante = "DONANTE"
    case receptor = "RECEPTOR"
    case administrador = "ADMINISTRADOR"
}

public enum RutaInicial: Equatable {
    case onboarding
    case inicioSesion
    case inicioDonante
    case inicioReceptor
    case rolNoSoportado
}
