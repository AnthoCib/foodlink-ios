package com.foodlink.app.entrega.domain;

import com.foodlink.app.shared.exception.ReglaNegocioException;
import com.foodlink.app.shared.domain.EntidadAuditable;
import com.foodlink.app.solicitud.domain.Reserva;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.OneToOne;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.Instant;

@Getter
@Setter
@NoArgsConstructor
@Entity
@Table(name = "entregas", schema = "donaciones")
public class Entrega extends EntidadAuditable {

    @OneToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "reserva_id", nullable = false, unique = true)
    private Reserva reserva;

    @Column(name = "programada_en", nullable = false)
    private Instant programadaEn;

    @Column(name = "entregada_en")
    private Instant entregadaEn;

    @Column(name = "beneficiarios_reales")
    private Integer beneficiariosReales;

    @Enumerated(EnumType.STRING)
    @Column(name = "estado", nullable = false, length = 40)
    private EstadoEntrega estado = EstadoEntrega.PENDIENTE;

    @Column(name = "confirmada_donante_en")
    private Instant confirmadaDonanteEn;

    @Column(name = "confirmada_receptor_en")
    private Instant confirmadaReceptorEn;

    @Column(name = "observacion", length = 1000)
    private String observacion;

    public void confirmarDonante() {
        if (estado == EstadoEntrega.CANCELADA) {
            throw new ReglaNegocioException("La entrega fue cancelada.");
        }
        if (estado == EstadoEntrega.COMPLETADA) {
            return;
        }
        if (confirmadaDonanteEn == null) {
            confirmadaDonanteEn = Instant.now();
        }
        recalcularEstado();
    }

    public void confirmarReceptor(Integer beneficiarios) {
        if (estado == EstadoEntrega.CANCELADA) {
            throw new ReglaNegocioException("La entrega fue cancelada.");
        }
        if (estado == EstadoEntrega.COMPLETADA) {
            return;
        }
        if (beneficiarios == null || beneficiarios < 1) {
            throw new ReglaNegocioException("Los beneficiarios reales deben ser mayores que cero.");
        }
        if (beneficiariosReales == null) {
            beneficiariosReales = beneficiarios;
        }
        if (confirmadaReceptorEn == null) {
            confirmadaReceptorEn = Instant.now();
        }
        recalcularEstado();
    }

    private void recalcularEstado() {
        if (confirmadaDonanteEn != null && confirmadaReceptorEn != null) {
            estado = EstadoEntrega.COMPLETADA;
            entregadaEn = Instant.now();
        } else if (confirmadaDonanteEn != null) {
            estado = EstadoEntrega.CONFIRMADA_DONANTE;
        } else if (confirmadaReceptorEn != null) {
            estado = EstadoEntrega.CONFIRMADA_RECEPTOR;
        }
    }
}
