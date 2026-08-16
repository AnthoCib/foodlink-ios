import Foundation

public struct ConfiguracionAPI {
    public let urlBase: URL
    public let tiempoEspera: TimeInterval

    public init(urlBase: URL, tiempoEspera: TimeInterval = 30) {
        self.urlBase = urlBase
        self.tiempoEspera = tiempoEspera
    }

    public static func local(puerto: Int = 8080) -> ConfiguracionAPI {
        ConfiguracionAPI(urlBase: URL(string: "http://localhost:\(puerto)")!)
    }
}
