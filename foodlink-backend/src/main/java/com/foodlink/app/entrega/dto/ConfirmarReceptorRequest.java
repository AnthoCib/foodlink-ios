package com.foodlink.app.entrega.dto;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;

public record ConfirmarReceptorRequest(@NotNull @Min(1) Integer beneficiariosReales) {
}
