import Foundation

enum FoodLinkDataMode {
    case mock
    case firebase
    case remote
}

enum AppConfig {
    /// Mantén `.mock` como modo oficial de demostración.
    /// `.firebase` expone la infraestructura opcional sin cambiar el flujo.
    /// `.remote` queda reservado para la futura integración REST.
    static let dataMode: FoodLinkDataMode = .mock

    /// Puede configurarse en Info.plist con la clave FOODLINK_API_BASE_URL.
    /// Mac + backend en la misma Mac: http://127.0.0.1:8080
    /// Backend en otra PC de la LAN: http://IP_DE_LA_PC:8080
    static var apiBaseURL: URL {
        if let raw = Bundle.main.object(forInfoDictionaryKey: "FOODLINK_API_BASE_URL") as? String,
           !raw.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
           let url = URL(string: raw) {
            return url
        }
        return URL(string: "http://127.0.0.1:8080")!
    }
}
