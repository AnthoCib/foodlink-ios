package com.foodlink.app.solicitud.repository;

import com.foodlink.app.solicitud.domain.EstadoSolicitud;
import com.foodlink.app.solicitud.domain.SolicitudDonacion;
import jakarta.persistence.LockModeType;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface SolicitudRepository extends JpaRepository<SolicitudDonacion, UUID> {

    boolean existsByPublicacionIdAndReceptorIdAndEstadoIn(UUID publicacionId, UUID receptorId, List<EstadoSolicitud> estados);

    Page<SolicitudDonacion> findByReceptorId(UUID receptorId, Pageable pageable);

    @Query("select s from SolicitudDonacion s where s.publicacion.donante.id = :donanteId")
    Page<SolicitudDonacion> findRecibidas(@Param("donanteId") UUID donanteId, Pageable pageable);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select s from SolicitudDonacion s where s.id = :id")
    Optional<SolicitudDonacion> findByIdForUpdate(@Param("id") UUID id);

    long countByEstado(EstadoSolicitud estado);
}
