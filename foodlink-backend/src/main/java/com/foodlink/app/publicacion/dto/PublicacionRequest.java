package com.foodlink.app.publicacion.dto;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Future;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

public record PublicacionRequest(
        @NotNull UUID categoriaId,
        @NotNull UUID unidadMedidaId,
        @NotBlank @Size(max = 140) String titulo,
        @NotBlank @Size(max = 2000) String descripcion,
        @NotNull @DecimalMin(value = "0.01") BigDecimal cantidad,
        @NotNull @Future Instant fechaVencimiento,
        @Size(max = 500) String imagenUrl,
        @NotBlank @Size(max = 220) String direccionRecojo,
        @NotBlank @Size(max = 100) String distrito,
        @NotNull @DecimalMin(value = "-90.0") @DecimalMax(value = "90.0") BigDecimal latitud,
        @NotNull @DecimalMin(value = "-180.0") @DecimalMax(value = "180.0") BigDecimal longitud
) {
}
