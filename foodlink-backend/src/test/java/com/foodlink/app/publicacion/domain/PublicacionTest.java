package com.foodlink.app.publicacion.domain;

import com.foodlink.app.shared.exception.ReglaNegocioException;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.time.Instant;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

class PublicacionTest {

    @Test
    void debeReservarCantidadDisponible() {
        Publicacion publicacion = publicacionDisponible(new BigDecimal("30.00"));

        publicacion.reservar(new BigDecimal("20.00"));

        assertEquals(new BigDecimal("10.00"), publicacion.getCantidadDisponible());
        assertEquals(EstadoPublicacion.PARCIALMENTE_RESERVADA, publicacion.getEstado());
    }

    @Test
    void noDebeReservarCantidadMayorALaDisponible() {
        Publicacion publicacion = publicacionDisponible(new BigDecimal("10.00"));

        assertThrows(ReglaNegocioException.class,
                () -> publicacion.reservar(new BigDecimal("11.00")));
    }

    private Publicacion publicacionDisponible(BigDecimal cantidad) {
        Publicacion publicacion = new Publicacion();
        publicacion.setCantidadTotal(cantidad);
        publicacion.setCantidadDisponible(cantidad);
        publicacion.setFechaVencimiento(Instant.now().plusSeconds(3600));
        publicacion.setEstado(EstadoPublicacion.DISPONIBLE);
        return publicacion;
    }
}
