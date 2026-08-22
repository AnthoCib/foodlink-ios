import Foundation

public enum CodificadorJSON {
    public static func codificar<T: Encodable>(_ valor: T) throws -> Data {
        let encoder = JSONEncoder()
        // Spring Boot expone el contrato JSON en camelCase.
        encoder.dateEncodingStrategy = .iso8601
        do {
            return try encoder.encode(valor)
        } catch {
            throw ErrorAplicacion.validacion("No se pudo preparar la información para enviarla.")
        }
    }
}
