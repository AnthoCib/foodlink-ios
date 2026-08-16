package com.foodlink.app.usuario.repository;

import com.foodlink.app.usuario.domain.Rol;
import com.foodlink.app.usuario.domain.RolCodigo;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;
import java.util.UUID;

public interface RolRepository extends JpaRepository<Rol, UUID> {
    Optional<Rol> findByCodigo(RolCodigo codigo);
}
