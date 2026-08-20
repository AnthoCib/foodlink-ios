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
        try estado.actualizar { publicaciones, solicitudes in
            guard let publicacion = publicaciones.first(
                where: { $0.id == nuevaSolicitud.publicacionId }
            ) else {
                throw ErrorAplicacion.noEncontrado(
                    "No se encontró la publicación."
                )
            }

            guard nuevaSolicitud.cantidad <= publicacion.cantidadDisponible else {
                throw ErrorAplicacion.validacion(
                    "La cantidad solicitada supera la disponibilidad actual."
                )
            }

            let solicitud = SolicitudDonacion(
                id: UUID(),
                publicacionId: nuevaSolicitud.publicacionId,
                publicacionTitulo: publicacion.titulo,
                solicitanteNombre: "Usuario receptor",
                cantidadSolicitada: nuevaSolicitud.cantidad,
                unidad: publicacion.unidad,
                beneficiariosEstimados: nuevaSolicitud.beneficiariosEstimados,
                mensaje: nuevaSolicitud.mensaje,
                fechaRecojoPropuesta: nuevaSolicitud.fechaRecojoPropuesta,
                estado: .pendiente,
                fechaCreacion: Date()
            )

            solicitudes.insert(solicitud, at: 0)
            return solicitud
        }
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
        try estado.actualizar { publicaciones, solicitudes in
            guard let indiceSolicitud = solicitudes.firstIndex(
                where: { $0.id == id }
            ) else {
                throw ErrorAplicacion.noEncontrado(
                    "No se encontró la solicitud."
                )
            }

            let solicitud = solicitudes[indiceSolicitud]
            guard solicitud.estado == .pendiente else {
                throw ErrorAplicacion.validacion(
                    "La solicitud ya fue resuelta."
                )
            }

            guard let indicePublicacion = publicaciones.firstIndex(
                where: { $0.id == solicitud.publicacionId }
            ) else {
                throw ErrorAplicacion.noEncontrado(
                    "No se encontró la publicación."
                )
            }

            let publicacion = publicaciones[indicePublicacion]
            guard solicitud.cantidadSolicitada <= publicacion.cantidadDisponible else {
                throw ErrorAplicacion.validacion(
                    "No hay stock suficiente para aceptar la solicitud."
                )
            }

            let nuevoDisponible =
                publicacion.cantidadDisponible - solicitud.cantidadSolicitada

            publicaciones[indicePublicacion] = publicacion.actualizada(
                cantidadDisponible: nuevoDisponible,
                estado: nuevoDisponible == 0 ? .reservada : .parcialmenteReservada
            )

            let aceptada = solicitud.actualizada(
                estado: .aceptada,
                motivoRechazo: nil
            )
            solicitudes[indiceSolicitud] = aceptada
            return aceptada
        }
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
        try estado.actualizar { _, solicitudes in
            guard let indice = solicitudes.firstIndex(
                where: { $0.id == id }
            ) else {
                throw ErrorAplicacion.noEncontrado(
                    "No se encontró la solicitud."
                )
            }

            let actual = solicitudes[indice]
            guard actual.estado == .pendiente else {
                throw ErrorAplicacion.validacion(
                    "La solicitud ya fue resuelta."
                )
            }

            let actualizada = actual.actualizada(
                estado: estadoNuevo,
                motivoRechazo: estadoNuevo == .rechazada ? motivo : nil
            )
            solicitudes[indice] = actualizada
            return actualizada
        }
    }
}

private extension PublicacionAlimento {
    func actualizada(
        cantidadDisponible: Double,
        estado: EstadoPublicacion
    ) -> PublicacionAlimento {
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
            donanteNombre: donanteNombre,
            donanteTipo: donanteTipo,
            distrito: distrito,
            direccionReferencia: direccionReferencia,
            coordenada: coordenada,
            distanciaKilometros: distanciaKilometros,
            imagenesURL: imagenesURL,
            imagenPrincipalDatos: imagenPrincipalDatos,
            estado: estado,
            calificacion: calificacion,
            cantidadResenas: cantidadResenas
        )
    }
}

private extension SolicitudDonacion {
    func actualizada(
        estado: EstadoSolicitud,
        motivoRechazo: String?
    ) -> SolicitudDonacion {
        SolicitudDonacion(
            id: id,
            publicacionId: publicacionId,
            publicacionTitulo: publicacionTitulo,
            imagenURL: imagenURL,
            solicitanteNombre: solicitanteNombre,
            cantidadSolicitada: cantidadSolicitada,
            unidad: unidad,
            beneficiariosEstimados: beneficiariosEstimados,
            mensaje: mensaje,
            motivoRechazo: motivoRechazo,
            fechaRecojoPropuesta: fechaRecojoPropuesta,
            estado: estado,
            fechaCreacion: fechaCreacion
        )
    }
}
