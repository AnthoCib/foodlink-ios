package com.foodlink.app.entrega.repository;

import com.foodlink.app.entrega.domain.Entrega;
import com.foodlink.app.entrega.domain.EstadoEntrega;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Optional;
import java.util.UUID;

public interface EntregaRepository extends JpaRepository<Entrega, UUID> {
    Optional<Entrega> findByReservaId(UUID reservaId);

    @Query("select e from Entrega e where e.reserva.donante.id = :usuarioId or e.reserva.receptor.id = :usuarioId")
    Page<Entrega> findMias(@Param("usuarioId") UUID usuarioId, Pageable pageable);

    long countByEstado(EstadoEntrega estado);

    @Query("select coalesce(sum(e.beneficiariosReales), 0) from Entrega e where e.estado = :estado")
    long sumarBeneficiariosPorEstado(@Param("estado") EstadoEntrega estado);
}
