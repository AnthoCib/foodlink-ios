public struct Coordenada: Codable, Equatable {
    public let latitud: Double
    public let longitud: Double

    public init(latitud: Double, longitud: Double) throws {
        guard (-90...90).contains(latitud) else {
            throw ErrorAplicacion.validacion("La latitud debe estar entre -90 y 90.")
        }
        guard (-180...180).contains(longitud) else {
            throw ErrorAplicacion.validacion("La longitud debe estar entre -180 y 180.")
        }
        self.latitud = latitud
        self.longitud = longitud
    }
}
