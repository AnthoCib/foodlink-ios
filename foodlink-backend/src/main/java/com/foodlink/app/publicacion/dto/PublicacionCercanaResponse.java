package com.foodlink.app.publicacion.dto;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

public record PublicacionCercanaResponse(
        UUID id,
        String titulo,
        String categoria,
        String unidadMedida,
        BigDecimal cantidadDisponible,
        String imagenUrl,
        String distrito,
        BigDecimal latitud,
        BigDecimal longitud,
        Instant fechaVencimiento,
        Double distanciaMetros
) {
}
