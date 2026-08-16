import Foundation

public enum Validador {
    public static func textoNoVacio(
        _ valor: String,
        campo: String
    ) throws -> String {
        let limpio = valor.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !limpio.isEmpty else {
            throw ErrorAplicacion.validacion("El campo \(campo) es obligatorio.")
        }
        return limpio
    }

    public static func longitud(
        _ valor: String,
        campo: String,
        minimo: Int,
        maximo: Int
    ) throws -> String {
        let limpio = try textoNoVacio(valor, campo: campo)
        guard limpio.count >= minimo else {
            throw ErrorAplicacion.validacion("\(campo) debe tener al menos \(minimo) caracteres.")
        }
        guard limpio.count <= maximo else {
            throw ErrorAplicacion.validacion("\(campo) no debe superar los \(maximo) caracteres.")
        }
        return limpio
    }

    public static func correo(_ valor: String) throws -> String {
        let limpio = try textoNoVacio(valor, campo: "correo")
        let patron = #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
        guard limpio.range(of: patron, options: .regularExpression) != nil else {
            throw ErrorAplicacion.validacion("Ingresa un correo electrónico válido.")
        }
        return limpio.lowercased()
    }

    public static func contrasena(_ valor: String) throws -> String {
        guard valor.count >= 8 else {
            throw ErrorAplicacion.validacion("La contraseña debe tener al menos 8 caracteres.")
        }
        guard valor.rangeOfCharacter(from: .letters) != nil,
              valor.rangeOfCharacter(from: .decimalDigits) != nil else {
            throw ErrorAplicacion.validacion("La contraseña debe incluir letras y números.")
        }
        return valor
    }

    public static func telefono(_ valor: String) throws -> String {
        let limpio = valor.filter { $0.isNumber || $0 == "+" }
        let cantidadDigitos = limpio.filter(\.isNumber).count
        guard (7...15).contains(cantidadDigitos) else {
            throw ErrorAplicacion.validacion("Ingresa un número de teléfono válido.")
        }
        return limpio
    }

    public static func cantidad(_ valor: Double, disponible: Double? = nil) throws -> Double {
        guard valor > 0 else {
            throw ErrorAplicacion.validacion("La cantidad debe ser mayor que cero.")
        }
        if let disponible, valor > disponible {
            throw ErrorAplicacion.validacion("La cantidad solicitada supera la cantidad disponible.")
        }
        return valor
    }

    public static func enteroPositivo(_ valor: Int, campo: String) throws -> Int {
        guard valor > 0 else {
            throw ErrorAplicacion.validacion("\(campo) debe ser mayor que cero.")
        }
        return valor
    }

    public static func fechaFutura(_ valor: Date, campo: String) throws -> Date {
        guard valor > Date() else {
            throw ErrorAplicacion.validacion("\(campo) debe ser posterior a la fecha actual.")
        }
        return valor
    }

    public static func distanciaKilometros(_ valor: Double) throws -> Double {
        guard (1...50).contains(valor) else {
            throw ErrorAplicacion.validacion("La distancia debe encontrarse entre 1 y 50 km.")
        }
        return valor
    }
}
