public final class AlmacenSesionMemoria: AlmacenSesion {
    private var sesion: SesionUsuario?

    public init(sesionInicial: SesionUsuario? = nil) {
        self.sesion = sesionInicial
    }

    public func guardar(_ sesion: SesionUsuario) throws {
        self.sesion = sesion
    }

    public func obtener() throws -> SesionUsuario? {
        sesion
    }

    public func limpiar() throws {
        sesion = nil
    }
}

public final class AlmacenPreferenciasMemoria: AlmacenPreferencias {
    public var onboardingCompletado: Bool

    public init(onboardingCompletado: Bool = false) {
        self.onboardingCompletado = onboardingCompletado
    }
}
