package com.foodlink.app.auth.dto;

import com.foodlink.app.usuario.domain.RolCodigo;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

public record RegistroRequest(
        @NotBlank @Size(min = 4, max = 60)
        @Pattern(regexp = "^[a-zA-Z0-9._-]+$", message = "solo puede contener letras, números, punto, guion y guion bajo")
        String username,

        @NotBlank @Email @Size(max = 160)
        String correo,

        @NotBlank @Size(min = 8, max = 72)
        String contrasena,

        @NotBlank @Size(max = 160)
        String nombres,

        @NotNull
        RolCodigo tipoUsuario
) {
}
