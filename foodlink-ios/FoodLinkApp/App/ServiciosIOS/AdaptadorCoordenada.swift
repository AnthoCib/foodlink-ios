import CoreLocation
import FoodLinkCore

extension Coordenada {
    var coordenadaCoreLocation: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitud, longitude: longitud)
    }
}
