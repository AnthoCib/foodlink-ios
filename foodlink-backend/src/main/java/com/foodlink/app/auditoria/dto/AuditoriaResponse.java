package com.foodlink.app.auditoria.dto;

import java.time.Instant;
import java.util.UUID;

public record AuditoriaResponse(
        UUID id,
        UUID actorUsuarioId,
        String accion,
        String modulo,
        String tipoRecurso,
        UUID recursoId,
        String direccionIp,
        String userAgent,
        String trazaId,
        String detalles,
        Instant fechaCreacion
) {
}
