package com.foodlink.app.categoria.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

public record CategoriaRequest(
        @NotBlank @Size(max = 40)
        @Pattern(regexp = "^[A-Z0-9_]+$", message = "debe estar en mayúsculas y usar guion bajo")
        String codigo,
        @NotBlank @Size(max = 100) String nombre
) {
}
