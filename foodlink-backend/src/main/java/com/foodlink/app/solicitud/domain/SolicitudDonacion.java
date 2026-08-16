package com.foodlink.app.solicitud.domain;

import com.foodlink.app.shared.exception.ReglaNegocioException;
import com.foodlink.app.shared.domain.EntidadAuditable;
import com.foodlink.app.usuario.domain.Usuario;
import com.foodlink.app.publicacion.domain.Publicacion;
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
@Table(name = "solicitudes", schema = "donaciones")
public class SolicitudDonacion extends EntidadAuditable {

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "publicacion_id", nullable = false)
    private Publicacion publicacion;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "receptor_id", nullable = false)
    private Usuario receptor;

    @Column(name = "cantidad_solicitada", nullable = false, precision = 12, scale = 2)
    private BigDecimal cantidadSolicitada;

    @Column(name = "beneficiarios_estimados", nullable = false)
    private Integer beneficiariosEstimados;

    @Column(name = "mensaje", length = 1000)
    private String mensaje;

    @Column(name = "fecha_recojo_propuesta", nullable = false)
    private Instant fechaRecojoPropuesta;

    @Enumerated(EnumType.STRING)
    @Column(name = "estado", nullable = false, length = 30)
    private EstadoSolicitud estado = EstadoSolicitud.PENDIENTE;

    @Column(name = "motivo_respuesta", length = 500)
    private String motivoRespuesta;

    public void aceptar() {
        if (estado != EstadoSolicitud.PENDIENTE) {
            throw new ReglaNegocioException("La solicitud ya fue procesada.");
        }
        estado = EstadoSolicitud.ACEPTADA;
    }

    public void rechazar(String motivo) {
        if (estado != EstadoSolicitud.PENDIENTE) {
            throw new ReglaNegocioException("La solicitud ya fue procesada.");
        }
        estado = EstadoSolicitud.RECHAZADA;
        motivoRespuesta = motivo;
    }

    public void cancelar() {
        if (estado != EstadoSolicitud.PENDIENTE) {
            throw new ReglaNegocioException("Solo se puede cancelar una solicitud pendiente.");
        }
        estado = EstadoSolicitud.CANCELADA;
    }

    public void expirar() {
        estado = EstadoSolicitud.EXPIRADA;
    }
}
