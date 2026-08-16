package com.foodlink.app.solicitud.repository;

import com.foodlink.app.solicitud.domain.EstadoReserva;
import com.foodlink.app.solicitud.domain.Reserva;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface ReservaRepository extends JpaRepository<Reserva, UUID> {
    Optional<Reserva> findBySolicitudId(UUID solicitudId);
    Page<Reserva> findByReceptorIdOrDonanteId(UUID receptorId, UUID donanteId, Pageable pageable);
    List<Reserva> findByEstadoAndExpiraEnBefore(EstadoReserva estado, Instant ahora);
    long countByEstado(EstadoReserva estado);
    long countByPublicacionIdAndEstadoIn(UUID publicacionId, List<EstadoReserva> estados);
}
