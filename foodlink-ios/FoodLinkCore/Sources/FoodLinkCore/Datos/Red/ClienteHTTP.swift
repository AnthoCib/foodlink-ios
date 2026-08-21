import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public enum MetodoHTTP: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case patch = "PATCH"
    case delete = "DELETE"
}

public struct SolicitudHTTP {
    public let ruta: String
    public let metodo: MetodoHTTP
    public let parametros: [URLQueryItem]
    public let cuerpo: Data?
    public let requiereAutenticacion: Bool

    public init(
        ruta: String,
        metodo: MetodoHTTP,
        parametros: [URLQueryItem] = [],
        cuerpo: Data? = nil,
        requiereAutenticacion: Bool = true
    ) {
        self.ruta = ruta
        self.metodo = metodo
        self.parametros = parametros
        self.cuerpo = cuerpo
        self.requiereAutenticacion = requiereAutenticacion
    }
}

public protocol ClienteHTTP {
    func ejecutar<Respuesta: Decodable>(
        _ solicitud: SolicitudHTTP,
        como tipo: Respuesta.Type
    ) async throws -> Respuesta
}

public final class ClienteURLSession: ClienteHTTP {
    private let configuracion: ConfiguracionAPI
    private let sesion: URLSession
    private let almacenSesion: any AlmacenSesion
    private let decodificador: JSONDecoder

    public init(
        configuracion: ConfiguracionAPI,
        almacenSesion: any AlmacenSesion,
        sesion: URLSession? = nil
    ) {
        self.configuracion = configuracion
        self.almacenSesion = almacenSesion

        if let sesion {
            self.sesion = sesion
        } else {
            let config = URLSessionConfiguration.default
            config.timeoutIntervalForRequest = configuracion.tiempoEspera
            config.timeoutIntervalForResource = configuracion.tiempoEspera
            self.sesion = URLSession(configuration: config)
        }

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let value = try container.decode(String.self)
            let fractional = ISO8601DateFormatter()
            fractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            if let date = fractional.date(from: value) { return date }
            let standard = ISO8601DateFormatter()
            standard.formatOptions = [.withInternetDateTime]
            if let date = standard.date(from: value) { return date }
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Fecha ISO-8601 inválida")
        }
        self.decodificador = decoder
    }

    public func ejecutar<Respuesta: Decodable>(
        _ solicitud: SolicitudHTTP,
        como tipo: Respuesta.Type
    ) async throws -> Respuesta {
        guard var componentes = URLComponents(
            url: configuracion.urlBase.appendingPathComponent(solicitud.ruta),
            resolvingAgainstBaseURL: false
        ) else {
            throw ErrorAplicacion.respuestaInvalida
        }
        componentes.queryItems = solicitud.parametros.isEmpty ? nil : solicitud.parametros
        guard let url = componentes.url else {
            throw ErrorAplicacion.respuestaInvalida
        }

        var peticion = URLRequest(url: url)
        peticion.httpMethod = solicitud.metodo.rawValue
        peticion.httpBody = solicitud.cuerpo
        peticion.setValue("application/json", forHTTPHeaderField: "Accept")
        if solicitud.cuerpo != nil {
            peticion.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        peticion.setValue(UUID().uuidString, forHTTPHeaderField: "X-Correlation-Id")

        if solicitud.requiereAutenticacion,
           let token = try almacenSesion.obtener()?.accessToken {
            peticion.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        do {
            registrarSolicitudDebug(peticion)
            let (datos, respuesta) = try await sesion.data(for: peticion)
            guard let respuestaHTTP = respuesta as? HTTPURLResponse else {
                throw ErrorAplicacion.respuestaInvalida
            }
            registrarRespuestaDebug(respuestaHTTP, datos: datos)

            guard (200...299).contains(respuestaHTTP.statusCode) else {
                throw mapearError(codigo: respuestaHTTP.statusCode, datos: datos)
            }

            do {
                return try decodificador.decode(Respuesta.self, from: datos)
            } catch {
                throw ErrorAplicacion.respuestaInvalida
            }
        } catch let error as ErrorAplicacion {
            throw error
        } catch {
            throw ErrorAplicacion.sinConexion
        }
    }

    private func mapearError(codigo: Int, datos: Data) -> ErrorAplicacion {
        let apiError = try? decodificador.decode(RespuestaAPIError.self, from: datos)
        let detalleValidacion = apiError?.errores
            .map { "\($0.campo): \($0.mensaje)" }
            .joined(separator: "\n")
        let mensaje = (detalleValidacion?.isEmpty == false ? detalleValidacion : nil)
            ?? apiError?.mensaje
            ?? "El servidor respondió con el código \(codigo)."

        switch codigo {
        case 401: return .noAutorizado
        case 403: return .prohibido
        case 404: return .noEncontrado(mensaje)
        case 409: return .conflicto(mensaje)
        default: return .servidor(codigo: codigo, mensaje: mensaje)
        }
    }

    private func registrarSolicitudDebug(_ request: URLRequest) {
#if DEBUG
        print("[FoodLink HTTP] \(request.httpMethod ?? "?") \(request.url?.absoluteString ?? "?")")
        if let body = request.httpBody {
            print("[FoodLink HTTP] REQUEST \(jsonSanitizado(body))")
        }
#endif
    }

    private func registrarRespuestaDebug(_ response: HTTPURLResponse, datos: Data) {
#if DEBUG
        print("[FoodLink HTTP] STATUS \(response.statusCode)")
        print("[FoodLink HTTP] RESPONSE \(jsonSanitizado(datos))")
#endif
    }

    private func jsonSanitizado(_ data: Data) -> String {
        guard let object = try? JSONSerialization.jsonObject(with: data) else {
            return String(data: data, encoding: .utf8) ?? "<datos no textuales>"
        }
        let sanitized = sanitizar(object)
        guard let result = try? JSONSerialization.data(withJSONObject: sanitized, options: [.sortedKeys]),
              let text = String(data: result, encoding: .utf8) else { return "<JSON>" }
        return text
    }

    private func sanitizar(_ value: Any) -> Any {
        if let dictionary = value as? [String: Any] {
            return dictionary.reduce(into: [String: Any]()) { result, entry in
                let key = entry.key
                let normalized = key.lowercased()
                if ["contrasena", "password", "accesstoken", "refreshtoken", "authorization"].contains(normalized) {
                    result[key] = "<redactado>"
                } else {
                    result[key] = sanitizar(entry.value)
                }
            }
        }
        if let array = value as? [Any] { return array.map(sanitizar) }
        return value
    }
}

private struct RespuestaAPIError: Decodable {
    let mensaje: String
    let errores: [CampoErrorAPI]
}
