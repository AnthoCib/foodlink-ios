import Foundation

@MainActor
public final class SplashViewModel {
    private let casoUso: ResolverRutaInicialCasoUso
    public private(set) var estado: EstadoCarga<RutaInicial> = .inactivo { didSet { alCambiarEstado?(estado) } }
    public var alCambiarEstado: ((EstadoCarga<RutaInicial>) -> Void)?

    public init(casoUso: ResolverRutaInicialCasoUso) { self.casoUso = casoUso }

    public func iniciar() {
        estado = .cargando
        do {
            estado = .exito(try casoUso.ejecutar())
        } catch {
            estado = .error(error.localizedDescription)
        }
    }
}

@MainActor
public final class OnboardingViewModel {
    private let preferencias: any AlmacenPreferencias
    public let totalPaginas = 3
    public private(set) var paginaActual = 0 { didSet { alCambiarPagina?(paginaActual) } }
    public var alCambiarPagina: ((Int) -> Void)?
    public var alFinalizar: (() -> Void)?

    public init(preferencias: any AlmacenPreferencias) { self.preferencias = preferencias }

    public func siguiente() {
        if paginaActual < totalPaginas - 1 {
            paginaActual += 1
        } else {
            finalizar()
        }
    }

    public func omitir() { finalizar() }

    private func finalizar() {
        preferencias.onboardingCompletado = true
        alFinalizar?()
    }
}
