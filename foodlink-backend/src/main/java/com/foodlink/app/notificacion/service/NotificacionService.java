package com.foodlink.app.notificacion.service;

import com.foodlink.app.shared.exception.RecursoNoEncontradoException;
import com.foodlink.app.shared.exception.ReglaNegocioException;
import com.foodlink.app.shared.security.SecurityUtils;
import com.foodlink.app.usuario.domain.Usuario;
import com.foodlink.app.notificacion.dto.NotificacionResponse;
import com.foodlink.app.notificacion.domain.EstadoNotificacion;
import com.foodlink.app.notificacion.domain.Notificacion;
import com.foodlink.app.notificacion.repository.NotificacionRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

@Service
@RequiredArgsConstructor
public class NotificacionService {

    private final NotificacionRepository repository;

    @Transactional(propagation = Propagation.REQUIRED)
    public void crear(Usuario usuario, String tipo, String titulo, String cuerpo) {
        Notificacion entity = new Notificacion();
        entity.setUsuario(usuario);
        entity.setTipo(tipo);
        entity.setTitulo(titulo);
        entity.setCuerpo(cuerpo);
        entity.setCanal("INTERNA");
        entity.setEstado(EstadoNotificacion.ENVIADA);
        repository.save(entity);
    }

    @Transactional(readOnly = true)
    public Page<NotificacionResponse> listarMias(Pageable pageable) {
        return repository.findByUsuarioId(SecurityUtils.usuarioIdActual(), pageable).map(this::toResponse);
    }

    @Transactional
    public NotificacionResponse marcarLeida(UUID id) {
        Notificacion entity = repository.findById(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("Notificación no encontrada."));
        if (!entity.getUsuario().getId().equals(SecurityUtils.usuarioIdActual())) {
            throw new ReglaNegocioException("No puedes modificar una notificación de otro usuario.");
        }
        entity.marcarLeida();
        return toResponse(repository.save(entity));
    }

    @Transactional(readOnly = true)
    public long contarNoLeidas() {
        return repository.countByUsuarioIdAndLeidaEnIsNull(SecurityUtils.usuarioIdActual());
    }

    private NotificacionResponse toResponse(Notificacion n) {
        return new NotificacionResponse(n.getId(), n.getTipo(), n.getTitulo(), n.getCuerpo(), n.getCanal(),
                n.getLeidaEn(), n.getEstado(), n.getFechaCreacion());
    }
}
