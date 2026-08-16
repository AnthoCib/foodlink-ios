//
//  RepositorioPerfilMock.swift
//  FoodLinkCore
//
//  Created by XCODE on 15/08/26.
//

import Foundation


public final class RepositorioPerfilMock:
    RepositorioPerfil {

    private var perfil: PerfilUsuario

    public init(
        perfil: PerfilUsuario = PerfilUsuario(
            id: DatosMock.usuarioReceptor.id,
            nombreCompleto: "María López",
            correo: "maria@foodlink.pe",
            telefono: "999888777",
            rol: .receptor,
            direccion: "Av. Principal 123",
            distrito: "Ventanilla",
            organizacion:
                "Centro Comunitario Ventanilla",
            donacionesRealizadas: 12,
            kilogramosMovilizados: 128
        )
    ) {
        self.perfil = perfil
    }

    public func obtenerPerfil()
        async throws -> PerfilUsuario {

        perfil
    }

    public func actualizarPerfil(
        _ perfil: PerfilUsuario
    ) async throws -> PerfilUsuario {

        self.perfil = perfil

        return perfil
    }
}
