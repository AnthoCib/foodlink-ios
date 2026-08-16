package com.foodlink.app.notificacion.domain;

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

import java.time.Instant;

@Getter
@Setter
@NoArgsConstructor
@Entity
@Table(name = "notificaciones", schema = "notificaciones")
public class Notificacion extends EntidadAuditable {

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "usuario_id", nullable = false)
    private Usuario usuario;

    @Column(name = "tipo", nullable = false, length = 60)
    private String tipo;

    @Column(name = "titulo", nullable = false, length = 160)
    private String titulo;

    @Column(name = "cuerpo", nullable = false, columnDefinition = "text")
    private String cuerpo;

    @Column(name = "canal", nullable = false, length = 30)
    private String canal = "INTERNA";

    @Column(name = "leida_en")
    private Instant leidaEn;

    @Enumerated(EnumType.STRING)
    @Column(name = "estado", nullable = false, length = 30)
    private EstadoNotificacion estado = EstadoNotificacion.ENVIADA;

    public void marcarLeida() {
        if (leidaEn == null) {
            leidaEn = Instant.now();
        }
    }
}
