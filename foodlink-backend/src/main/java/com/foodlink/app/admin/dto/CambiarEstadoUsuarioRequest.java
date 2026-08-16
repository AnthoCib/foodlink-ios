package com.foodlink.app.admin.dto;

import com.foodlink.app.usuario.domain.EstadoUsuario;
import jakarta.validation.constraints.NotNull;

public record CambiarEstadoUsuarioRequest(@NotNull EstadoUsuario estado) {
}
