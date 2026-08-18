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
                return solicitud.estado == .pendiente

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

        let publicacionesConocidas = Set(estado.publicaciones.map(\.id))

        return estado.solicitudes.filter { solicitud in
            guard publicacionesConocidas.contains(solicitud.publicacionId) else {
                return false
            }

            if pendientes {
                return solicitud.estado == .pendiente
            }

            return [
                .aceptada,
                .rechazada,
                .cancelada,
                .expirada
            ].contains(solicitud.estado)
        }
    }

    public func aceptar(
        id: UUID
    ) async throws -> SolicitudDonacion {

        try cambiarEstado(
            id: id,
            estadoNuevo: .aceptada,
            motivo: nil
        )
    }

    public func rechazar(
        id: UUID,
        motivo: String?
    ) async throws -> SolicitudDonacion {

        try cambiarEstado(
            id: id,
            estadoNuevo: .rechazada,
            motivo: motivo
        )
    }

    private func cambiarEstado(
        id: UUID,
        estadoNuevo: EstadoSolicitud,
        motivo: String?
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

        guard actual.estado == .pendiente else {
            throw ErrorAplicacion.validacion(
                "La solicitud ya fue resuelta."
            )
        }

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
            motivoRechazo:
                estadoNuevo == .rechazada ? motivo : nil,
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
