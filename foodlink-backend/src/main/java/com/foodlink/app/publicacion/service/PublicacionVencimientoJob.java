package com.foodlink.app.publicacion.service;

import com.foodlink.app.publicacion.domain.EstadoPublicacion;
import com.foodlink.app.publicacion.repository.PublicacionRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;

@Component
@RequiredArgsConstructor
public class PublicacionVencimientoJob {

    private final PublicacionRepository repository;

    @Scheduled(fixedDelayString = "${app.publicaciones.expiration-job-ms:300000}")
    @Transactional
    public void marcarVencidas() {
        var publicaciones = repository.findByEstadoInAndFechaVencimientoBefore(
                List.of(
                        EstadoPublicacion.DISPONIBLE,
                        EstadoPublicacion.PARCIALMENTE_RESERVADA,
                        EstadoPublicacion.PENDIENTE_REVISION
                ),
                Instant.now()
        );
        publicaciones.forEach(publicacion -> {
            publicacion.marcarVencida();
            repository.save(publicacion);
        });
    }
}
