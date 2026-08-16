package com.foodlink.app.auditoria.repository;

import com.foodlink.app.auditoria.domain.Auditoria;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface AuditoriaRepository extends JpaRepository<Auditoria, UUID> {
}
