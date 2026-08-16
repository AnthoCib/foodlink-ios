//
//  RepositorioSolicitudesMock.swift
//  FoodLinkCore
//
//  Created by XCODE on 15/08/26.
//

import Foundation

public final class RepositorioSolicitudesMock:
    RepositorioSolicitudes {

    private let estado: EstadoFoodLinkMock

    public init(
        estado: EstadoFoodLinkMock = EstadoFoodLinkMock()
    ) {
        self.estado = estado
    }

    public func crear(
        _ nuevaSolicitud: NuevaSolicitud
    ) async throws -> SolicitudDonacion {

        guard let publicacion =
                estado.publicaciones.first(
                    where: {
                        $0.id ==
                        nuevaSolicitud.publicacionId
                    }
                )
        else {
            throw ErrorAplicacion.noEncontrado(
                "No se encontró la publicación."
            )
        }

        let solicitud = SolicitudDonacion(
            id: UUID(),
            publicacionId:
                nuevaSolicitud.publicacionId,
            publicacionTitulo:
                publicacion.titulo,
            solicitanteNombre:
                "Usuario receptor",
            cantidadSolicitada:
                nuevaSolicitud.cantidad,
            unidad:
                publicacion.unidad,
            beneficiariosEstimados:
                nuevaSolicitud.beneficiariosEstimados,
            mensaje:
                nuevaSolicitud.mensaje,
            fechaRecojoPropuesta:
                nuevaSolicitud.fechaRecojoPropuesta,
            estado:
                .pendiente,
            fechaCreacion:
                Date()
        )

        estado.solicitudes.insert(
            solicitud,
            at: 0
        )

        print(
            "✅ Solicitudes: \(estado.solicitudes.count)"
        )

        return solicitud
    }

    public func listarMias(
        segmento: SegmentoSolicitudes
    ) async throws -> [SolicitudDonacion] {

        estado.solicitudes.filter { solicitud in

            switch segmento {

            case .activas:
                return [
                    .pendiente,
                    .aceptada
                ].contains(solicitud.estado)

            case .completadas:
                return solicitud.estado == .aceptada

            case .canceladas:
                return [
                    .cancelada,
                    .rechazada,
                    .expirada
                ].contains(solicitud.estado)
            }
        }
    }

    public func listarRecibidas(
        pendientes: Bool
    ) async throws -> [SolicitudDonacion] {

        estado.solicitudes.filter {
            pendientes
            ? $0.estado == .pendiente
            : $0.estado != .pendiente
        }
    }

    public func aceptar(
        id: UUID
    ) async throws -> SolicitudDonacion {

        try cambiarEstado(
            id: id,
            estadoNuevo: .aceptada
        )
    }

    public func rechazar(
        id: UUID,
        motivo: String?
    ) async throws -> SolicitudDonacion {

        try cambiarEstado(
            id: id,
            estadoNuevo: .rechazada
        )
    }

    private func cambiarEstado(
        id: UUID,
        estadoNuevo: EstadoSolicitud
    ) throws -> SolicitudDonacion {

        guard let indice =
                estado.solicitudes.firstIndex(
                    where: { $0.id == id }
                )
        else {
            throw ErrorAplicacion.noEncontrado(
                "No se encontró la solicitud."
            )
        }

        let actual =
            estado.solicitudes[indice]

        let actualizada = SolicitudDonacion(
            id: actual.id,
            publicacionId:
                actual.publicacionId,
            publicacionTitulo:
                actual.publicacionTitulo,
            imagenURL:
                actual.imagenURL,
            solicitanteNombre:
                actual.solicitanteNombre,
            cantidadSolicitada:
                actual.cantidadSolicitada,
            unidad:
                actual.unidad,
            beneficiariosEstimados:
                actual.beneficiariosEstimados,
            mensaje:
                actual.mensaje,
            fechaRecojoPropuesta:
                actual.fechaRecojoPropuesta,
            estado:
                estadoNuevo,
            fechaCreacion:
                actual.fechaCreacion
        )

        estado.solicitudes[indice] =
            actualizada

        return actualizada
    }
}
