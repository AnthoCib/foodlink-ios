package com.foodlink.app.unidadmedida.repository;

import com.foodlink.app.unidadmedida.domain.UnidadMedida;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface UnidadMedidaRepository extends JpaRepository<UnidadMedida, UUID> {
    boolean existsByCodigoIgnoreCase(String codigo);
}
