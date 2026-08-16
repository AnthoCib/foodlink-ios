package com.foodlink.app.usuario.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record UsuarioRequest(
        @NotBlank(message = "Los nombres son obligatorios.")
        @Size(max = 160, message = "Los nombres no pueden superar 160 caracteres.")
        String nombres,

        @NotBlank(message = "El correo es obligatorio.")
        @Email(message = "El correo no tiene un formato válido.")
        @Size(max = 160, message = "El correo no puede superar 160 caracteres.")
        String correo
) {
}
