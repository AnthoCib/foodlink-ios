package com.foodlink.app.auditoria.domain;

import com.foodlink.app.shared.domain.EntidadAuditable;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.UUID;

@Getter
@Setter
@NoArgsConstructor
@Entity
@Table(name = "auditorias", schema = "auditoria")
public class Auditoria extends EntidadAuditable {

    @Column(name = "actor_usuario_id")
    private UUID actorUsuarioId;

    @Column(name = "accion", nullable = false, length = 80)
    private String accion;

    @Column(name = "modulo", nullable = false, length = 60)
    private String modulo;

    @Column(name = "tipo_recurso", nullable = false, length = 80)
    private String tipoRecurso;

    @Column(name = "recurso_id")
    private UUID recursoId;

    @Column(name = "direccion_ip", length = 80)
    private String direccionIp;

    @Column(name = "user_agent", length = 500)
    private String userAgent;

    @Column(name = "traza_id", length = 100)
    private String trazaId;

    @Column(name = "detalles", columnDefinition = "text")
    private String detalles;
}
