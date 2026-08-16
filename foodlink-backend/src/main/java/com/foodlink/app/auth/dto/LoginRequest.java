package com.foodlink.app.auth.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record LoginRequest(
        @NotBlank @Size(max = 160) String identificador,
        @NotBlank @Size(max = 72) String contrasena
) {
}
