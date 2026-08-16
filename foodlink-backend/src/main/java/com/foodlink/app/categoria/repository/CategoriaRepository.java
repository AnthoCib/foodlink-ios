package com.foodlink.app.categoria.repository;

import com.foodlink.app.categoria.domain.Categoria;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface CategoriaRepository extends JpaRepository<Categoria, UUID> {
    boolean existsByCodigoIgnoreCase(String codigo);
}
