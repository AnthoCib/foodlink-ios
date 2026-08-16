package com.foodlink.app.notificacion.dto;

import com.foodlink.app.notificacion.domain.EstadoNotificacion;

import java.time.Instant;
import java.util.UUID;

public record NotificacionResponse(
        UUID id,
        String tipo,
        String titulo,
        String cuerpo,
        String canal,
        Instant leidaEn,
        EstadoNotificacion estado,
        Instant fechaCreacion
) {
}
