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
            let (datos, respuesta) = try await sesion.data(for: peticion)
            guard let respuestaHTTP = respuesta as? HTTPURLResponse else {
                throw ErrorAplicacion.respuestaInvalida
            }
            registrarHTTPDebug(peticion, estado: respuestaHTTP.statusCode)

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

    private func registrarHTTPDebug(_ request: URLRequest, estado: Int) {
#if DEBUG
        let endpoint = request.url?.path(percentEncoded: false) ?? "?"
        print("[FoodLink HTTP] \(request.httpMethod ?? "?") \(endpoint) -> \(estado)")
#endif
    }
}

private struct RespuestaAPIError: Decodable {
    let mensaje: String
    let errores: [CampoErrorAPI]
}
