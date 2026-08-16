package com.foodlink.app.unidadmedida.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

public record UnidadMedidaRequest(
        @NotBlank @Size(max = 30)
        @Pattern(regexp = "^[A-Z0-9_]+$", message = "debe estar en mayúsculas y usar guion bajo")
        String codigo,
        @NotBlank @Size(max = 80) String nombre,
        @NotBlank @Size(max = 30) String tipo
) {
}
