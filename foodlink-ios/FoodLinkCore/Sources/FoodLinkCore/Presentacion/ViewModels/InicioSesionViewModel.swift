import Foundation

@MainActor
public final class InicioSesionViewModel {
    private let casoUso: IniciarSesionCasoUso

    public var identificador = ""
    public var contrasena = ""
    public private(set) var estado: EstadoOperacion = .inactivo { didSet { alCambiarEstado?(estado) } }
    public var alCambiarEstado: ((EstadoOperacion) -> Void)?
    public var alIniciarSesion: ((SesionUsuario) -> Void)?

    public init(casoUso: IniciarSesionCasoUso) { self.casoUso = casoUso }

    public func iniciarSesion() async {
        if case .procesando = estado { return }
        estado = .procesando
        do {
            let sesion = try await casoUso.ejecutar(identificador: identificador, contrasena: contrasena)
            estado = .completado("Inicio de sesión correcto.")
            alIniciarSesion?(sesion)
        } catch {
            estado = .error(error.localizedDescription)
        }
    }
}
