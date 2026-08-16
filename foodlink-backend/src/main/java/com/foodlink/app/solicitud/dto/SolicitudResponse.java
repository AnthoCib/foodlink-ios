package com.foodlink.app.solicitud.dto;

import com.foodlink.app.solicitud.domain.EstadoSolicitud;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

public record SolicitudResponse(
        UUID id,
        UUID publicacionId,
        String publicacionTitulo,
        UUID receptorId,
        String receptorNombre,
        BigDecimal cantidadSolicitada,
        Integer beneficiariosEstimados,
        String mensaje,
        Instant fechaRecojoPropuesta,
        EstadoSolicitud estado,
        String motivoRespuesta,
        Instant fechaCreacion
) {
}
