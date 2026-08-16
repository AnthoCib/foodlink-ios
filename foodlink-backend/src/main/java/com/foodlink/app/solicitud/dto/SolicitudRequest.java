package com.foodlink.app.solicitud.dto;

import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Future;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.math.BigDecimal;
import java.time.Instant;

public record SolicitudRequest(
        @NotNull @DecimalMin("0.01") BigDecimal cantidadSolicitada,
        @NotNull @Min(1) Integer beneficiariosEstimados,
        @Size(max = 1000) String mensaje,
        @NotNull @Future Instant fechaRecojoPropuesta
) {
}
