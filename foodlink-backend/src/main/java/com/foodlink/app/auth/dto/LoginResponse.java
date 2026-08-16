package com.foodlink.app.auth.dto;

import com.foodlink.app.usuario.dto.UsuarioResponse;

public record LoginResponse(
        String tipo,
        String accessToken,
        String refreshToken,
        long expiraEnSegundos,
        UsuarioResponse usuario
) {
}
