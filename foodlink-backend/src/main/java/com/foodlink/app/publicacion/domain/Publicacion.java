package com.foodlink.app.publicacion.domain;

import com.foodlink.app.categoria.domain.Categoria;
import com.foodlink.app.unidadmedida.domain.UnidadMedida;
import com.foodlink.app.shared.exception.ReglaNegocioException;
import com.foodlink.app.shared.domain.EntidadAuditable;
import com.foodlink.app.usuario.domain.Usuario;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.Instant;

@Getter
@Setter
@NoArgsConstructor
@Entity
@Table(name = "publicaciones", schema = "donaciones")
public class Publicacion extends EntidadAuditable {

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "donante_id", nullable = false)
    private Usuario donante;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "categoria_id", nullable = false)
    private Categoria categoria;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "unidad_medida_id", nullable = false)
    private UnidadMedida unidadMedida;

    @Column(name = "titulo", nullable = false, length = 140)
    private String titulo;

    @Column(name = "descripcion", nullable = false, columnDefinition = "text")
    private String descripcion;

    @Column(name = "cantidad_total", nullable = false, precision = 12, scale = 2)
    private BigDecimal cantidadTotal;

    @Column(name = "cantidad_disponible", nullable = false, precision = 12, scale = 2)
    private BigDecimal cantidadDisponible;

    @Column(name = "fecha_vencimiento", nullable = false)
    private Instant fechaVencimiento;

    @Enumerated(EnumType.STRING)
    @Column(name = "estado", nullable = false, length = 40)
    private EstadoPublicacion estado;

    @Column(name = "imagen_url", length = 500)
    private String imagenUrl;

    @Column(name = "direccion_recojo", nullable = false, length = 220)
    private String direccionRecojo;

    @Column(name = "distrito", nullable = false, length = 100)
    private String distrito;

    @Column(name = "latitud", nullable = false, precision = 10, scale = 7)
    private BigDecimal latitud;

    @Column(name = "longitud", nullable = false, precision = 10, scale = 7)
    private BigDecimal longitud;

    @Column(name = "motivo_moderacion", length = 500)
    private String motivoModeracion;

    public boolean estaDisponible() {
        return (estado == EstadoPublicacion.DISPONIBLE || estado == EstadoPublicacion.PARCIALMENTE_RESERVADA)
                && fechaVencimiento.isAfter(Instant.now())
                && cantidadDisponible.compareTo(BigDecimal.ZERO) > 0;
    }

    public void aprobar() {
        if (estado != EstadoPublicacion.PENDIENTE_REVISION && estado != EstadoPublicacion.RECHAZADA) {
            throw new ReglaNegocioException("La publicación no se encuentra pendiente de revisión.");
        }
        estado = EstadoPublicacion.DISPONIBLE;
        motivoModeracion = null;
    }

    public void rechazar(String motivo) {
        if (estado != EstadoPublicacion.PENDIENTE_REVISION) {
            throw new ReglaNegocioException("La publicación no puede rechazarse en su estado actual.");
        }
        estado = EstadoPublicacion.RECHAZADA;
        motivoModeracion = motivo;
    }

    public void reservar(BigDecimal cantidad) {
        if (!estaDisponible()) {
            throw new ReglaNegocioException("La publicación ya no está disponible.");
        }
        if (cantidad == null || cantidad.compareTo(BigDecimal.ZERO) <= 0) {
            throw new ReglaNegocioException("La cantidad debe ser mayor que cero.");
        }
        if (cantidad.compareTo(cantidadDisponible) > 0) {
            throw new ReglaNegocioException("La cantidad solicitada supera la cantidad disponible.");
        }
        cantidadDisponible = cantidadDisponible.subtract(cantidad);
        estado = cantidadDisponible.compareTo(BigDecimal.ZERO) == 0
                ? EstadoPublicacion.RESERVADA
                : EstadoPublicacion.PARCIALMENTE_RESERVADA;
    }

    public void liberar(BigDecimal cantidad) {
        cantidadDisponible = cantidadDisponible.add(cantidad);
        if (cantidadDisponible.compareTo(cantidadTotal) > 0) {
            cantidadDisponible = cantidadTotal;
        }
        estado = cantidadDisponible.compareTo(cantidadTotal) == 0
                ? EstadoPublicacion.DISPONIBLE
                : EstadoPublicacion.PARCIALMENTE_RESERVADA;
    }

    public void cancelar() {
        if (estado == EstadoPublicacion.PARCIALMENTE_RESERVADA
                || estado == EstadoPublicacion.RESERVADA
                || estado == EstadoPublicacion.ENTREGADA) {
            throw new ReglaNegocioException("No se puede cancelar una publicación con reservas o entregas.");
        }
        estado = EstadoPublicacion.CANCELADA;
    }

    public void marcarVencida() {
        if (estado == EstadoPublicacion.DISPONIBLE
                || estado == EstadoPublicacion.PARCIALMENTE_RESERVADA
                || estado == EstadoPublicacion.PENDIENTE_REVISION) {
            estado = EstadoPublicacion.VENCIDA;
        }
    }

    public void marcarEntregadaSiAgotada() {
        if (cantidadDisponible.compareTo(BigDecimal.ZERO) == 0) {
            estado = EstadoPublicacion.ENTREGADA;
        }
    }
}
