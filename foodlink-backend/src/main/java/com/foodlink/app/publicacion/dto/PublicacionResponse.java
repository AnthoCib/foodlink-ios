package com.foodlink.app.publicacion.dto;

import com.foodlink.app.publicacion.domain.EstadoPublicacion;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

public record PublicacionResponse(
        UUID id,
        UUID donanteId,
        String donanteNombre,
        UUID categoriaId,
        String categoria,
        UUID unidadMedidaId,
        String unidadMedida,
        String titulo,
        String descripcion,
        BigDecimal cantidadTotal,
        BigDecimal cantidadDisponible,
        Instant fechaVencimiento,
        EstadoPublicacion estado,
        String imagenUrl,
        String direccionRecojo,
        String distrito,
        BigDecimal latitud,
        BigDecimal longitud,
        String motivoModeracion,
        Instant fechaCreacion
) {
}
