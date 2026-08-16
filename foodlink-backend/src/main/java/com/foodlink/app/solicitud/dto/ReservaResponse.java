package com.foodlink.app.solicitud.dto;

import com.foodlink.app.solicitud.domain.EstadoReserva;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

public record ReservaResponse(
        UUID id,
        UUID solicitudId,
        UUID publicacionId,
        String publicacionTitulo,
        UUID donanteId,
        UUID receptorId,
        BigDecimal cantidadReservada,
        Instant expiraEn,
        EstadoReserva estado,
        String direccionRecojo,
        String distrito,
        BigDecimal latitud,
        BigDecimal longitud
) {
}
