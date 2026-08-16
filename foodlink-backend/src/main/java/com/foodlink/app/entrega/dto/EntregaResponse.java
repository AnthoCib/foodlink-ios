package com.foodlink.app.entrega.dto;

import com.foodlink.app.entrega.domain.EstadoEntrega;

import java.time.Instant;
import java.util.UUID;

public record EntregaResponse(
        UUID id,
        UUID reservaId,
        UUID publicacionId,
        String publicacionTitulo,
        UUID donanteId,
        UUID receptorId,
        Instant programadaEn,
        Instant entregadaEn,
        Integer beneficiariosReales,
        EstadoEntrega estado,
        Instant confirmadaDonanteEn,
        Instant confirmadaReceptorEn,
        String observacion
) {
}
