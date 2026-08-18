import Foundation

public struct ResolverRutaInicialCasoUso {
    private let almacenSesion: any AlmacenSesion
    private let preferencias: any AlmacenPreferencias

    public init(almacenSesion: any AlmacenSesion, preferencias: any AlmacenPreferencias) {
        self.almacenSesion = almacenSesion
        self.preferencias = preferencias
    }

    public func ejecutar() throws -> RutaInicial {
        guard preferencias.onboardingCompletado else {
            return .onboarding
        }
        guard let sesion = try almacenSesion.obtener() else {
            return .inicioSesion
        }
        switch sesion.usuario.rol {
        case .donante:
            return .inicioDonante
        case .receptor:
            return .inicioReceptor
        case .administrador:
            return .rolNoSoportado
        }
    }
}

public struct IniciarSesionCasoUso {
    private let repositorio: any RepositorioAutenticacion
    private let almacenSesion: any AlmacenSesion

    public init(repositorio: any RepositorioAutenticacion, almacenSesion: any AlmacenSesion) {
        self.repositorio = repositorio
        self.almacenSesion = almacenSesion
    }

    public func ejecutar(identificador: String, contrasena: String) async throws -> SesionUsuario {
        let identificadorLimpio = try Validador.textoNoVacio(
            identificador,
            campo: "usuario o correo"
        ).lowercased()
        if identificadorLimpio.contains("@") {
            _ = try Validador.correo(identificadorLimpio)
        }
        _ = try Validador.contrasena(contrasena)
        let sesion = try await repositorio.iniciarSesion(
            identificador: identificadorLimpio,
            contrasena: contrasena
        )
        try almacenSesion.guardar(sesion)
        return sesion
    }
}

public struct CerrarSesionCasoUso {
    private let repositorio: any RepositorioAutenticacion
    private let almacenSesion: any AlmacenSesion

    public init(repositorio: any RepositorioAutenticacion, almacenSesion: any AlmacenSesion) {
        self.repositorio = repositorio
        self.almacenSesion = almacenSesion
    }

    public func ejecutar() async throws {
        do {
            try await repositorio.cerrarSesion()
        } catch {
            try almacenSesion.limpiar()
            throw error
        }
        try almacenSesion.limpiar()
    }
}
