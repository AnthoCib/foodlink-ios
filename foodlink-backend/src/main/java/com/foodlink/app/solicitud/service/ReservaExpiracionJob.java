package com.foodlink.app.solicitud.service;

import com.foodlink.app.notificacion.service.NotificacionService;
import com.foodlink.app.publicacion.repository.PublicacionRepository;
import com.foodlink.app.solicitud.domain.EstadoReserva;
import com.foodlink.app.solicitud.repository.ReservaRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;

@Component
@RequiredArgsConstructor
public class ReservaExpiracionJob {

    private final ReservaRepository reservaRepository;
    private final PublicacionRepository publicacionRepository;
    private final NotificacionService notificacionService;

    @Scheduled(fixedDelayString = "${app.reservas.expiration-job-ms}")
    @Transactional
    public void expirarReservas() {
        var reservas = reservaRepository.findByEstadoAndExpiraEnBefore(EstadoReserva.ACTIVA, Instant.now());
        for (var reserva : reservas) {
            reserva.setEstado(EstadoReserva.EXPIRADA);
            reserva.getSolicitud().expirar();
            reserva.getPublicacion().liberar(reserva.getCantidadReservada());
            publicacionRepository.save(reserva.getPublicacion());
            reservaRepository.save(reserva);
            notificacionService.crear(reserva.getReceptor(), "RESERVA_EXPIRADA",
                    "Reserva expirada", "La reserva de " + reserva.getPublicacion().getTitulo() + " expiró.");
        }
    }
}
