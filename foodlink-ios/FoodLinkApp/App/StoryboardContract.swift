import UIKit

enum StoryboardID {
    static let splash = "splashVC"
    static let onboarding = "onboardingVC"
    static let login = "loginVC"

    static let receptorTabBar = "receptorTabBar"
    static let donanteTabBar = "donanteTabBar"

    static let inicioReceptor = "inicioReceptorVC"
    static let explorar = "explorarVC"
    static let detalleAlimento = "detalleAlimentoVC"
    static let solicitarDonacion = "solicitarDonacionVC"
    static let misSolicitudes = "misSolicitudesVC"

    static let inicioDonante = "inicioDonanteVC"
    static let publicarAlimento = "publicarAlimentoVC"
    static let solicitudesRecibidas = "solicitudesRecibidasVC"
}

enum TabIndex {
    static let inicio = 0
    static let segundo = 1
    static let tercero = 2
}

enum SegueID {
    /// Crea estos segues desde el VIEW CONTROLLER (icono amarillo), no desde la celda/botón.
    static let mostrarDetalleAlimento = "showDetalleAlimento"
    static let mostrarSolicitarDonacion = "showSolicitarDonacion"
}

enum CellID {
    static let alimento = "FoodCell"
    static let solicitud = "RequestCell"
    static let solicitudRecibida = "ReceivedRequestCell"
}
