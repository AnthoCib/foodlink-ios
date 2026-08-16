package com.foodlink.app.solicitud.service;

import com.foodlink.app.shared.exception.ConflictoException;
import com.foodlink.app.shared.exception.RecursoNoEncontradoException;
import com.foodlink.app.shared.exception.ReglaNegocioException;
import com.foodlink.app.shared.security.SecurityUtils;
import com.foodlink.app.usuario.domain.Usuario;
import com.foodlink.app.usuario.repository.UsuarioRepository;
import com.foodlink.app.notificacion.service.NotificacionService;
import com.foodlink.app.publicacion.domain.Publicacion;
import com.foodlink.app.publicacion.repository.PublicacionRepository;
import com.foodlink.app.solicitud.dto.SolicitudRequest;
import com.foodlink.app.solicitud.dto.ReservaResponse;
import com.foodlink.app.solicitud.dto.SolicitudResponse;
import com.foodlink.app.solicitud.domain.EstadoReserva;
import com.foodlink.app.solicitud.domain.EstadoSolicitud;
import com.foodlink.app.solicitud.domain.Reserva;
import com.foodlink.app.solicitud.domain.SolicitudDonacion;
import com.foodlink.app.solicitud.repository.ReservaRepository;
import com.foodlink.app.solicitud.repository.SolicitudRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class SolicitudService {

    private final SolicitudRepository solicitudRepository;
    private final ReservaRepository reservaRepository;
    private final PublicacionRepository publicacionRepository;
    private final UsuarioRepository usuarioRepository;
    private final NotificacionService notificacionService;

    @Value("${app.reservas.ttl-hours}")
    private long ttlHoras;

    @Transactional
    public SolicitudResponse crear(UUID publicacionId, SolicitudRequest request) {
        UUID receptorId = SecurityUtils.usuarioIdActual();
        Publicacion publicacion = publicacionRepository.findById(publicacionId)
                .orElseThrow(() -> new RecursoNoEncontradoException("Publicación no encontrada."));
        if (!publicacion.estaDisponible()) {
            throw new ReglaNegocioException("La publicación no está disponible.");
        }
        if (publicacion.getDonante().getId().equals(receptorId)) {
            throw new ReglaNegocioException("El donante no puede solicitar su propia publicación.");
        }
        if (request.cantidadSolicitada().compareTo(publicacion.getCantidadDisponible()) > 0) {
            throw new ReglaNegocioException("La cantidad solicitada supera la disponible.");
        }
        if (request.fechaRecojoPropuesta().isAfter(publicacion.getFechaVencimiento())) {
            throw new ReglaNegocioException("La fecha propuesta de recojo debe ser anterior al vencimiento.");
        }
        boolean duplicada = solicitudRepository.existsByPublicacionIdAndReceptorIdAndEstadoIn(
                publicacionId, receptorId, List.of(EstadoSolicitud.PENDIENTE, EstadoSolicitud.ACEPTADA));
        if (duplicada) {
            throw new ConflictoException("Ya existe una solicitud activa para esta publicación.");
        }

        Usuario receptor = usuarioRepository.findById(receptorId)
                .orElseThrow(() -> new RecursoNoEncontradoException("Usuario no encontrado."));
        SolicitudDonacion solicitud = new SolicitudDonacion();
        solicitud.setPublicacion(publicacion);
        solicitud.setReceptor(receptor);
        solicitud.setCantidadSolicitada(request.cantidadSolicitada());
        solicitud.setBeneficiariosEstimados(request.beneficiariosEstimados());
        solicitud.setMensaje(request.mensaje());
        solicitud.setFechaRecojoPropuesta(request.fechaRecojoPropuesta());
        solicitud.setEstado(EstadoSolicitud.PENDIENTE);
        SolicitudDonacion guardada = solicitudRepository.save(solicitud);

        notificacionService.crear(publicacion.getDonante(), "SOLICITUD_RECIBIDA",
                "Nueva solicitud recibida", "Recibiste una solicitud para: " + publicacion.getTitulo());
        return toResponse(guardada);
    }

    @Transactional
    public ReservaResponse aceptar(UUID solicitudId) {
        SolicitudDonacion solicitud = solicitudRepository.findByIdForUpdate(solicitudId)
                .orElseThrow(() -> new RecursoNoEncontradoException("Solicitud no encontrada."));
        validarDonante(solicitud);
        Publicacion publicacion = publicacionRepository.findFirstById(solicitud.getPublicacion().getId())
                .orElseThrow(() -> new RecursoNoEncontradoException("Publicación no encontrada."));

        solicitud.aceptar();
        publicacion.reservar(solicitud.getCantidadSolicitada());

        Reserva reserva = new Reserva();
        reserva.setSolicitud(solicitud);
        reserva.setPublicacion(publicacion);
        reserva.setDonante(publicacion.getDonante());
        reserva.setReceptor(solicitud.getReceptor());
        reserva.setCantidadReservada(solicitud.getCantidadSolicitada());
        reserva.setExpiraEn(Instant.now().plus(ttlHoras, ChronoUnit.HOURS));
        reserva.setEstado(EstadoReserva.ACTIVA);

        solicitudRepository.save(solicitud);
        publicacionRepository.save(publicacion);
        Reserva guardada = reservaRepository.save(reserva);
        notificacionService.crear(solicitud.getReceptor(), "SOLICITUD_ACEPTADA",
                "Solicitud aceptada", "Tu solicitud para " + publicacion.getTitulo() + " fue aceptada.");
        return toReservaResponse(guardada);
    }

    @Transactional
    public SolicitudResponse rechazar(UUID solicitudId, String motivo) {
        SolicitudDonacion solicitud = solicitudRepository.findByIdForUpdate(solicitudId)
                .orElseThrow(() -> new RecursoNoEncontradoException("Solicitud no encontrada."));
        validarDonante(solicitud);
        solicitud.rechazar(motivo);
        notificacionService.crear(solicitud.getReceptor(), "SOLICITUD_RECHAZADA",
                "Solicitud rechazada", "Tu solicitud para " + solicitud.getPublicacion().getTitulo() + " fue rechazada.");
        return toResponse(solicitudRepository.save(solicitud));
    }

    @Transactional
    public void cancelar(UUID solicitudId) {
        SolicitudDonacion solicitud = solicitudRepository.findByIdForUpdate(solicitudId)
                .orElseThrow(() -> new RecursoNoEncontradoException("Solicitud no encontrada."));
        if (!solicitud.getReceptor().getId().equals(SecurityUtils.usuarioIdActual())) {
            throw new ReglaNegocioException("Solo el receptor puede cancelar su solicitud.");
        }
        solicitud.cancelar();
        solicitudRepository.save(solicitud);
    }

    @Transactional(readOnly = true)
    public Page<SolicitudResponse> mias(Pageable pageable) {
        return solicitudRepository.findByReceptorId(SecurityUtils.usuarioIdActual(), pageable).map(this::toResponse);
    }

    @Transactional(readOnly = true)
    public Page<SolicitudResponse> recibidas(Pageable pageable) {
        return solicitudRepository.findRecibidas(SecurityUtils.usuarioIdActual(), pageable).map(this::toResponse);
    }

    @Transactional(readOnly = true)
    public Page<ReservaResponse> reservasMias(Pageable pageable) {
        UUID id = SecurityUtils.usuarioIdActual();
        return reservaRepository.findByReceptorIdOrDonanteId(id, id, pageable).map(this::toReservaResponse);
    }

    public ReservaResponse toReservaResponse(Reserva r) {
        return new ReservaResponse(r.getId(), r.getSolicitud().getId(), r.getPublicacion().getId(),
                r.getPublicacion().getTitulo(), r.getDonante().getId(), r.getReceptor().getId(),
                r.getCantidadReservada(), r.getExpiraEn(), r.getEstado(),
                r.getPublicacion().getDireccionRecojo(), r.getPublicacion().getDistrito(),
                r.getPublicacion().getLatitud(), r.getPublicacion().getLongitud());
    }

    public SolicitudResponse toResponse(SolicitudDonacion s) {
        return new SolicitudResponse(s.getId(), s.getPublicacion().getId(), s.getPublicacion().getTitulo(),
                s.getReceptor().getId(), s.getReceptor().getNombres(), s.getCantidadSolicitada(),
                s.getBeneficiariosEstimados(), s.getMensaje(), s.getFechaRecojoPropuesta(), s.getEstado(),
                s.getMotivoRespuesta(), s.getFechaCreacion());
    }

    private void validarDonante(SolicitudDonacion solicitud) {
        if (!solicitud.getPublicacion().getDonante().getId().equals(SecurityUtils.usuarioIdActual())) {
            throw new ReglaNegocioException("Solo el donante propietario puede responder la solicitud.");
        }
    }
}
