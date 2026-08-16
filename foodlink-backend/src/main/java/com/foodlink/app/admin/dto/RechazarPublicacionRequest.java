package com.foodlink.app.admin.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record RechazarPublicacionRequest(@NotBlank @Size(max = 500) String motivo) {
}
