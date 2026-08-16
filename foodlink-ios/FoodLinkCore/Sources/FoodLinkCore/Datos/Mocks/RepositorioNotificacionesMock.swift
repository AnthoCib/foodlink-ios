//
//  RepositorioNotificacionesMock.swift
//  FoodLinkCore
//
//  Created by XCODE on 15/08/26.
//

import Foundation

public final class RepositorioNotificacionesMock:
    RepositorioNotificaciones {

    private var notificaciones: [Notificacion]

    public init(
        notificaciones: [Notificacion] =
            DatosMock.notificaciones
    ) {
        self.notificaciones = notificaciones
    }

    public func listar(
        filtro: FiltroNotificacion
    ) async throws -> [Notificacion] {

        guard filtro != .todas else {
            return notificaciones
        }

        let tipo =
            filtro.rawValue.uppercased()

        return notificaciones.filter {
            $0.tipo
                .uppercased()
                .contains(tipo.dropLast())
        }
    }

    public func marcarLeida(
        id: UUID
    ) async throws {

        guard let indice =
                notificaciones.firstIndex(
                    where: { $0.id == id }
                )
        else {
            return
        }

        let actual =
            notificaciones[indice]

        notificaciones[indice] =
            Notificacion(
                id: actual.id,
                tipo: actual.tipo,
                titulo: actual.titulo,
                mensaje: actual.mensaje,
                estado: .leida,
                fechaCreacion:
                    actual.fechaCreacion
            )
    }
}
