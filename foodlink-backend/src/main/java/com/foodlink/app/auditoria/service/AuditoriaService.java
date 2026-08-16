package com.foodlink.app.auditoria.service;

import com.foodlink.app.auditoria.dto.AuditoriaResponse;
import com.foodlink.app.auditoria.domain.Auditoria;
import com.foodlink.app.auditoria.repository.AuditoriaRepository;
import com.foodlink.app.shared.security.SecurityUtils;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.slf4j.MDC;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

import java.util.UUID;

@Service
@RequiredArgsConstructor
public class AuditoriaService {

    private final AuditoriaRepository repository;

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void registrar(String accion, String modulo, String tipoRecurso, UUID recursoId, String detalles) {
        Auditoria auditoria = new Auditoria();
        auditoria.setActorUsuarioId(SecurityUtils.principalActual().map(p -> p.getId()).orElse(null));
        auditoria.setAccion(accion);
        auditoria.setModulo(modulo);
        auditoria.setTipoRecurso(tipoRecurso);
        auditoria.setRecursoId(recursoId);
        auditoria.setTrazaId(MDC.get("correlationId"));
        auditoria.setDetalles(detalles);

        var attrs = RequestContextHolder.getRequestAttributes();
        if (attrs instanceof ServletRequestAttributes servletAttrs) {
            HttpServletRequest request = servletAttrs.getRequest();
            auditoria.setDireccionIp(obtenerIp(request));
            auditoria.setUserAgent(request.getHeader("User-Agent"));
        }
        repository.save(auditoria);
    }

    @Transactional(readOnly = true)
    public Page<AuditoriaResponse> listar(Pageable pageable) {
        return repository.findAll(pageable).map(this::toResponse);
    }

    private String obtenerIp(HttpServletRequest request) {
        String forwarded = request.getHeader("X-Forwarded-For");
        if (forwarded != null && !forwarded.isBlank()) {
            return forwarded.split(",")[0].trim();
        }
        return request.getRemoteAddr();
    }

    private AuditoriaResponse toResponse(Auditoria a) {
        return new AuditoriaResponse(a.getId(), a.getActorUsuarioId(), a.getAccion(), a.getModulo(),
                a.getTipoRecurso(), a.getRecursoId(), a.getDireccionIp(), a.getUserAgent(), a.getTrazaId(),
                a.getDetalles(), a.getFechaCreacion());
    }
}
