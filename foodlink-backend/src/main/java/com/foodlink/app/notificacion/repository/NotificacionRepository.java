package com.foodlink.app.notificacion.repository;

import com.foodlink.app.notificacion.domain.Notificacion;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface NotificacionRepository extends JpaRepository<Notificacion, UUID> {
    Page<Notificacion> findByUsuarioId(UUID usuarioId, Pageable pageable);
    long countByUsuarioIdAndLeidaEnIsNull(UUID usuarioId);
}
