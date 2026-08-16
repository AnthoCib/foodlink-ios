import Foundation
import Security
import FoodLinkCore

final class AlmacenSesionKeychain: AlmacenSesion {
    private let servicio = "com.foodlink.app.sesion"
    private let cuenta = "sesion-usuario"

    func guardar(_ sesion: SesionUsuario) throws {
        let datos = try JSONEncoder().encode(sesion)
        try limpiar()
        let consulta: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: servicio,
            kSecAttrAccount as String: cuenta,
            kSecValueData as String: datos
        ]
        let estado = SecItemAdd(consulta as CFDictionary, nil)
        guard estado == errSecSuccess else {
            throw ErrorAplicacion.desconocido("No se pudo guardar la sesión de forma segura.")
        }
    }

    func obtener() throws -> SesionUsuario? {
        let consulta: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: servicio,
            kSecAttrAccount as String: cuenta,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var resultado: AnyObject?
        let estado = SecItemCopyMatching(consulta as CFDictionary, &resultado)
        if estado == errSecItemNotFound { return nil }
        guard estado == errSecSuccess, let datos = resultado as? Data else {
            throw ErrorAplicacion.desconocido("No se pudo leer la sesión guardada.")
        }
        return try JSONDecoder().decode(SesionUsuario.self, from: datos)
    }

    func limpiar() throws {
        let consulta: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: servicio,
            kSecAttrAccount as String: cuenta
        ]
        let estado = SecItemDelete(consulta as CFDictionary)
        guard estado == errSecSuccess || estado == errSecItemNotFound else {
            throw ErrorAplicacion.desconocido("No se pudo eliminar la sesión guardada.")
        }
    }
}
