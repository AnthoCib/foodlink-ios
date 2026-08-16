package com.foodlink.app.publicacion.repository;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

public interface PublicacionCercanaProjection {
    UUID getId();
    String getTitulo();
    String getCategoria();
    String getUnidadMedida();
    BigDecimal getCantidadDisponible();
    String getImagenUrl();
    String getDistrito();
    BigDecimal getLatitud();
    BigDecimal getLongitud();
    Instant getFechaVencimiento();
    Double getDistanciaMetros();
}
