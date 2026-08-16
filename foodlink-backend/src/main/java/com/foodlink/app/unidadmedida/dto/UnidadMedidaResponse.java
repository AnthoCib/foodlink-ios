package com.foodlink.app.unidadmedida.dto;

import java.util.UUID;

public record UnidadMedidaResponse(UUID id, String codigo, String nombre, String tipo, boolean activo) {
}
