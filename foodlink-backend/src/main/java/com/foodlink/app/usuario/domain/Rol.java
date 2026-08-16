package com.foodlink.app.usuario.domain;

import com.foodlink.app.shared.domain.EntidadAuditable;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@NoArgsConstructor
@Entity
@Table(name = "roles", schema = "seguridad")
public class Rol extends EntidadAuditable {

    @Enumerated(EnumType.STRING)
    @Column(name = "codigo", nullable = false, unique = true, length = 30)
    private RolCodigo codigo;

    @Column(name = "nombre", nullable = false, length = 80)
    private String nombre;

    public Rol(RolCodigo codigo, String nombre) {
        this.codigo = codigo;
        this.nombre = nombre;
    }
}
