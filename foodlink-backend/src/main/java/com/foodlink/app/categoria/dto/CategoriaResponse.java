package com.foodlink.app.categoria.dto;

import java.util.UUID;

public record CategoriaResponse(UUID id, String codigo, String nombre, boolean activo) {
}
