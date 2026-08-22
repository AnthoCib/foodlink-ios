import Foundation
import FoodLinkCore

#if canImport(FirebaseCore)
import FirebaseCore
#endif

#if canImport(FirebaseFirestore)
import FirebaseFirestore
#endif

enum FirebaseFoodLinkError: LocalizedError {
    case noConfigurado
    case datosInvalidos

    var errorDescription: String? {
        switch self {
        case .noConfigurado:
            return "Firebase no está configurado en esta instalación."
        case .datosInvalidos:
            return "Los datos de Firebase no tienen un formato válido."
        }
    }
}

protocol FirestoreFoodLinkServiceProtocol {
    var estaDisponible: Bool { get }

    func guardarPublicacionDemo(_ publicacion: PublicacionAlimento) async throws
    func listarPublicacionesDemo() async throws -> [PublicacionAlimento]
    func guardarSolicitudDemo(_ solicitud: SolicitudDonacion) async throws
    func listarSolicitudesDemo() async throws -> [SolicitudDonacion]
    func actualizarEstadoSolicitudDemo(
        id: UUID,
        estado: EstadoSolicitud,
        motivo: String?
    ) async throws
}

final class FirestoreFoodLinkService: FirestoreFoodLinkServiceProtocol {
    private enum Coleccion {
        static let publicaciones = "demo_publicaciones"
        static let solicitudes = "demo_solicitudes"
    }

    var estaDisponible: Bool {
        #if canImport(FirebaseCore) && canImport(FirebaseFirestore)
        return FirebaseApp.app() != nil
        #else
        return false
        #endif
    }

    func guardarPublicacionDemo(_ publicacion: PublicacionAlimento) async throws {
        #if canImport(FirebaseCore) && canImport(FirebaseFirestore)
        let datos = try FirebaseJSON.encode(PublicacionFirebaseDTO(publicacion))
        try await ejecutar { firestore, completion in
            firestore.collection(Coleccion.publicaciones)
                .document(publicacion.id.uuidString)
                .setData(datos, merge: true, completion: completion)
        }
        #else
        throw FirebaseFoodLinkError.noConfigurado
        #endif
    }

    func listarPublicacionesDemo() async throws -> [PublicacionAlimento] {
        #if canImport(FirebaseCore) && canImport(FirebaseFirestore)
        let snapshot = try await obtenerDocumentos(Coleccion.publicaciones)
        return try snapshot.documents.map {
            try FirebaseJSON.decode(PublicacionFirebaseDTO.self, from: $0.data()).dominio()
        }
        #else
        throw FirebaseFoodLinkError.noConfigurado
        #endif
    }

    func guardarSolicitudDemo(_ solicitud: SolicitudDonacion) async throws {
        #if canImport(FirebaseCore) && canImport(FirebaseFirestore)
        let datos = try FirebaseJSON.encode(SolicitudFirebaseDTO(solicitud))
        try await ejecutar { firestore, completion in
            firestore.collection(Coleccion.solicitudes)
                .document(solicitud.id.uuidString)
                .setData(datos, merge: true, completion: completion)
        }
        #else
        throw FirebaseFoodLinkError.noConfigurado
        #endif
    }

    func listarSolicitudesDemo() async throws -> [SolicitudDonacion] {
        #if canImport(FirebaseCore) && canImport(FirebaseFirestore)
        let snapshot = try await obtenerDocumentos(Coleccion.solicitudes)
        return try snapshot.documents.map {
            try FirebaseJSON.decode(SolicitudFirebaseDTO.self, from: $0.data()).dominio()
        }
        #else
        throw FirebaseFoodLinkError.noConfigurado
        #endif
    }

    func actualizarEstadoSolicitudDemo(
        id: UUID,
        estado: EstadoSolicitud,
        motivo: String?
    ) async throws {
        #if canImport(FirebaseCore) && canImport(FirebaseFirestore)
        let datos: [String: Any] = ["estado": estado.rawValue]
        // El motivo es privado y nunca se replica en Firebase.
        _ = motivo

        try await ejecutar { firestore, completion in
            firestore.collection(Coleccion.solicitudes)
                .document(id.uuidString)
                .updateData(datos, completion: completion)
        }
        #else
        throw FirebaseFoodLinkError.noConfigurado
        #endif
    }

    #if canImport(FirebaseCore) && canImport(FirebaseFirestore)
    private var firestore: Firestore? {
        guard FirebaseApp.app() != nil else { return nil }
        return Firestore.firestore()
    }

    private func ejecutar(
        _ operation: @escaping (Firestore, @escaping (Error?) -> Void) -> Void
    ) async throws {
        guard let firestore else {
            throw FirebaseFoodLinkError.noConfigurado
        }

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            operation(firestore) { error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: ())
                }
            }
        }
    }

    private func obtenerDocumentos(
        _ coleccion: String
    ) async throws -> QuerySnapshot {
        guard let firestore else {
            throw FirebaseFoodLinkError.noConfigurado
        }

        return try await withCheckedThrowingContinuation { continuation in
            firestore.collection(coleccion).getDocuments { snapshot, error in
                if let error {
                    continuation.resume(throwing: error)
                } else if let snapshot {
                    continuation.resume(returning: snapshot)
                } else {
                    continuation.resume(throwing: FirebaseFoodLinkError.datosInvalidos)
                }
            }
        }
    }
    #endif
}

private struct PublicacionFirebaseDTO: Codable {
    let id: UUID
    let titulo: String
    let descripcion: String
    let categoria: CategoriaAlimento
    let cantidadTotal: Double
    let cantidadDisponible: Double
    let unidad: String
    let fechaVencimiento: Date
    let fechaRecojo: Date?
    let donanteId: UUID
    let donanteTipo: String
    let distrito: String
    let estado: EstadoPublicacion

    init(_ publicacion: PublicacionAlimento) {
        id = publicacion.id
        titulo = publicacion.titulo
        descripcion = publicacion.descripcion
        categoria = publicacion.categoria
        cantidadTotal = publicacion.cantidadTotal
        cantidadDisponible = publicacion.cantidadDisponible
        unidad = publicacion.unidad
        fechaVencimiento = publicacion.fechaVencimiento
        fechaRecojo = publicacion.fechaRecojo
        donanteId = publicacion.donanteId
        donanteTipo = publicacion.donanteTipo
        distrito = publicacion.distrito
        estado = publicacion.estado
    }

    func dominio() throws -> PublicacionAlimento {
        PublicacionAlimento(
            id: id,
            titulo: titulo,
            descripcion: descripcion,
            categoria: categoria,
            cantidadTotal: cantidadTotal,
            cantidadDisponible: cantidadDisponible,
            unidad: unidad,
            fechaVencimiento: fechaVencimiento,
            fechaRecojo: fechaRecojo,
            donanteId: donanteId,
            donanteNombre: "Donante demo",
            donanteTipo: donanteTipo,
            distrito: distrito,
            direccionReferencia: nil,
            coordenada: nil,
            estado: estado
        )
    }
}

private struct SolicitudFirebaseDTO: Codable {
    let id: UUID
    let publicacionId: UUID
    let publicacionTitulo: String
    let solicitanteId: UUID
    let cantidadSolicitada: Double
    let unidad: String
    let beneficiariosEstimados: Int
    let fechaRecojoPropuesta: Date
    let estado: EstadoSolicitud
    let fechaCreacion: Date

    init(_ solicitud: SolicitudDonacion) {
        id = solicitud.id
        publicacionId = solicitud.publicacionId
        publicacionTitulo = solicitud.publicacionTitulo
        solicitanteId = solicitud.solicitanteId
        cantidadSolicitada = solicitud.cantidadSolicitada
        unidad = solicitud.unidad
        beneficiariosEstimados = solicitud.beneficiariosEstimados
        fechaRecojoPropuesta = solicitud.fechaRecojoPropuesta
        estado = solicitud.estado
        fechaCreacion = solicitud.fechaCreacion
    }

    func dominio() -> SolicitudDonacion {
        SolicitudDonacion(
            id: id,
            publicacionId: publicacionId,
            publicacionTitulo: publicacionTitulo,
            solicitanteId: solicitanteId,
            solicitanteNombre: "Receptor demo",
            cantidadSolicitada: cantidadSolicitada,
            unidad: unidad,
            beneficiariosEstimados: beneficiariosEstimados,
            fechaRecojoPropuesta: fechaRecojoPropuesta,
            estado: estado,
            fechaCreacion: fechaCreacion
        )
    }
}

enum FirebaseJSON {
    static func encode<T: Encodable>(_ value: T) throws -> [String: Any] {
        let data = try JSONEncoder().encode(value)
        guard let object = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw FirebaseFoodLinkError.datosInvalidos
        }
        return object
    }

    static func decode<T: Decodable>(_ type: T.Type, from object: [String: Any]) throws -> T {
        let data = try JSONSerialization.data(withJSONObject: object)
        return try JSONDecoder().decode(type, from: data)
    }
}
