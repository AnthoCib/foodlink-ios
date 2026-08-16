package com.foodlink.app.entrega.service;

import com.foodlink.app.shared.exception.ConflictoException;
import com.foodlink.app.shared.exception.RecursoNoEncontradoException;
import com.foodlink.app.shared.exception.ReglaNegocioException;
import com.foodlink.app.shared.security.SecurityUtils;
import com.foodlink.app.entrega.dto.EntregaRequest;
import com.foodlink.app.entrega.dto.EntregaResponse;
import com.foodlink.app.entrega.domain.Entrega;
import com.foodlink.app.entrega.repository.EntregaRepository;
import com.foodlink.app.notificacion.service.NotificacionService;
import com.foodlink.app.publicacion.repository.PublicacionRepository;
import com.foodlink.app.solicitud.domain.EstadoReserva;
import com.foodlink.app.solicitud.domain.Reserva;
import com.foodlink.app.solicitud.repository.ReservaRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class EntregaService {

    private final EntregaRepository entregaRepository;
    private final ReservaRepository reservaRepository;
    private final PublicacionRepository publicacionRepository;
    private final NotificacionService notificacionService;

    @Transactional
    public EntregaResponse crear(UUID reservaId, EntregaRequest request) {
        Reserva reserva = reservaRepository.findById(reservaId)
                .orElseThrow(() -> new RecursoNoEncontradoException("Reserva no encontrada."));
        if (!reserva.getDonante().getId().equals(SecurityUtils.usuarioIdActual())) {
            throw new ReglaNegocioException("Solo el donante puede coordinar la entrega.");
        }
        if (reserva.getEstado() != EstadoReserva.ACTIVA && reserva.getEstado() != EstadoReserva.EN_COORDINACION) {
            throw new ReglaNegocioException("La reserva no está activa.");
        }
        if (entregaRepository.findByReservaId(reservaId).isPresent()) {
            throw new ConflictoException("La reserva ya tiene una entrega registrada.");
        }

        Entrega entrega = new Entrega();
        entrega.setReserva(reserva);
        entrega.setProgramadaEn(request.programadaEn());
        entrega.setObservacion(request.observacion());
        reserva.setEstado(EstadoReserva.EN_COORDINACION);
        reservaRepository.save(reserva);
        Entrega guardada = entregaRepository.save(entrega);

        notificacionService.crear(reserva.getReceptor(), "ENTREGA_PROGRAMADA", "Entrega programada",
                "La entrega de " + reserva.getPublicacion().getTitulo() + " fue programada.");
        return toResponse(guardada);
    }

    @Transactional
    public EntregaResponse confirmarDonante(UUID entregaId) {
        Entrega entrega = buscar(entregaId);
        if (!entrega.getReserva().getDonante().getId().equals(SecurityUtils.usuarioIdActual())) {
            throw new ReglaNegocioException("Solo el donante de la reserva puede confirmar la entrega.");
        }
        entrega.confirmarDonante();
        completarSiCorresponde(entrega);
        notificacionService.crear(entrega.getReserva().getReceptor(), "ENTREGA_CONFIRMADA_DONANTE",
                "Donante confirmó la entrega", "El donante confirmó la entrega de " + entrega.getReserva().getPublicacion().getTitulo());
        return toResponse(entregaRepository.save(entrega));
    }

    @Transactional
    public EntregaResponse confirmarReceptor(UUID entregaId, Integer beneficiariosReales) {
        Entrega entrega = buscar(entregaId);
        if (!entrega.getReserva().getReceptor().getId().equals(SecurityUtils.usuarioIdActual())) {
            throw new ReglaNegocioException("Solo el receptor de la reserva puede confirmar la recepción.");
        }
        entrega.confirmarReceptor(beneficiariosReales);
        completarSiCorresponde(entrega);
        notificacionService.crear(entrega.getReserva().getDonante(), "ENTREGA_CONFIRMADA_RECEPTOR",
                "Receptor confirmó la entrega", "El receptor confirmó la entrega de " + entrega.getReserva().getPublicacion().getTitulo());
        return toResponse(entregaRepository.save(entrega));
    }

    @Transactional(readOnly = true)
    public Page<EntregaResponse> listarMias(Pageable pageable) {
        return entregaRepository.findMias(SecurityUtils.usuarioIdActual(), pageable).map(this::toResponse);
    }

    @Transactional(readOnly = true)
    public EntregaResponse obtener(UUID id) {
        Entrega entrega = buscar(id);
        UUID actual = SecurityUtils.usuarioIdActual();
        if (!entrega.getReserva().getDonante().getId().equals(actual)
                && !entrega.getReserva().getReceptor().getId().equals(actual)) {
            throw new ReglaNegocioException("No puedes consultar esta entrega.");
        }
        return toResponse(entrega);
    }

    private void completarSiCorresponde(Entrega entrega) {
        if (entrega.getEstado() == com.foodlink.app.entrega.domain.EstadoEntrega.COMPLETADA) {
            Reserva reserva = entrega.getReserva();
            reserva.setEstado(EstadoReserva.ENTREGADA);
            reservaRepository.save(reserva);
            long reservasPendientes = reservaRepository.countByPublicacionIdAndEstadoIn(
                    reserva.getPublicacion().getId(),
                    List.of(EstadoReserva.ACTIVA, EstadoReserva.EN_COORDINACION, EstadoReserva.LISTA_PARA_ENTREGA));
            if (reservasPendientes == 0) {
                reserva.getPublicacion().marcarEntregadaSiAgotada();
                publicacionRepository.save(reserva.getPublicacion());
            }
        }
    }

    private Entrega buscar(UUID id) {
        return entregaRepository.findById(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("Entrega no encontrada."));
    }

    private EntregaResponse toResponse(Entrega e) {
        return new EntregaResponse(e.getId(), e.getReserva().getId(), e.getReserva().getPublicacion().getId(),
                e.getReserva().getPublicacion().getTitulo(), e.getReserva().getDonante().getId(),
                e.getReserva().getReceptor().getId(), e.getProgramadaEn(), e.getEntregadaEn(),
                e.getBeneficiariosReales(), e.getEstado(), e.getConfirmadaDonanteEn(),
                e.getConfirmadaReceptorEn(), e.getObservacion());
    }
}
