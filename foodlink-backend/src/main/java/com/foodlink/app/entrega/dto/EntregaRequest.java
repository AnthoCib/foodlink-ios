package com.foodlink.app.entrega.dto;

import jakarta.validation.constraints.FutureOrPresent;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.time.Instant;

public record EntregaRequest(
        @NotNull @FutureOrPresent Instant programadaEn,
        @Size(max = 1000) String observacion
) {
}
