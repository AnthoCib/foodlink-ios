package com.foodlink.app.solicitud.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record RechazarSolicitudRequest(@NotBlank @Size(max = 500) String motivo) {
}
