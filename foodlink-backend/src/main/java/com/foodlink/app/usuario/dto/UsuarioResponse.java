package com.foodlink.app.usuario.dto;

import com.foodlink.app.usuario.domain.EstadoUsuario;
import com.foodlink.app.usuario.domain.RolCodigo;

import java.time.Instant;
import java.util.Set;
import java.util.UUID;

public record UsuarioResponse(
        UUID id,
        String username,
        String correo,
        String nombres,
        EstadoUsuario estado,
        Set<RolCodigo> roles,
        Instant fechaCreacion
) {
}
