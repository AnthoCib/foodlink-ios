package com.foodlink.app.admin.service;

import com.foodlink.app.admin.dto.DashboardResponse;
import com.foodlink.app.auditoria.service.AuditoriaService;
import com.foodlink.app.entrega.domain.EstadoEntrega;
import com.foodlink.app.entrega.repository.EntregaRepository;
import com.foodlink.app.shared.exception.RecursoNoEncontradoException;
import com.foodlink.app.shared.exception.ReglaNegocioException;
import com.foodlink.app.shared.security.SecurityUtils;
import com.foodlink.app.usuario.dto.UsuarioResponse;
import com.foodlink.app.auth.service.AuthService;
import com.foodlink.app.usuario.domain.EstadoUsuario;
import com.foodlink.app.usuario.repository.UsuarioRepository;
import com.foodlink.app.publicacion.dto.PublicacionResponse;
import com.foodlink.app.publicacion.service.PublicacionService;
import com.foodlink.app.publicacion.domain.EstadoPublicacion;
import com.foodlink.app.publicacion.repository.PublicacionRepository;
import com.foodlink.app.solicitud.domain.EstadoReserva;
import com.foodlink.app.solicitud.domain.EstadoSolicitud;
import com.foodlink.app.solicitud.repository.ReservaRepository;
import com.foodlink.app.solicitud.repository.SolicitudRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

@Service
@RequiredArgsConstructor
public class AdminService {

    private final UsuarioRepository usuarioRepository;
    private final PublicacionRepository publicacionRepository;
    private final SolicitudRepository solicitudRepository;
    private final ReservaRepository reservaRepository;
    private final EntregaRepository entregaRepository;
    private final PublicacionService publicacionService;
    private final AuthService autenticacionService;
    private final AuditoriaService auditoriaService;

    @Transactional(readOnly = true)
    public DashboardResponse dashboard() {
        return new DashboardResponse(
                usuarioRepository.count(),
                publicacionRepository.countByEstado(EstadoPublicacion.DISPONIBLE)
                        + publicacionRepository.countByEstado(EstadoPublicacion.PARCIALMENTE_RESERVADA),
                publicacionRepository.countByEstado(EstadoPublicacion.PENDIENTE_REVISION),
                solicitudRepository.countByEstado(EstadoSolicitud.PENDIENTE),
                reservaRepository.countByEstado(EstadoReserva.ACTIVA),
                entregaRepository.countByEstado(EstadoEntrega.COMPLETADA),
                entregaRepository.sumarBeneficiariosPorEstado(EstadoEntrega.COMPLETADA)
        );
    }



    @Transactional(readOnly = true)
    public Page<UsuarioResponse> listarUsuarios(Pageable pageable) {
        return usuarioRepository.findAll(pageable).map(autenticacionService::toResponse);
    }

    @Transactional
    public UsuarioResponse cambiarEstadoUsuario(UUID id, EstadoUsuario estado) {
        if (id.equals(SecurityUtils.usuarioIdActual()) && estado != EstadoUsuario.ACTIVO) {
            throw new ReglaNegocioException("No puedes bloquear o desactivar tu propia cuenta administrativa.");
        }
        var usuario = usuarioRepository.findById(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("Usuario no encontrado."));
        usuario.setEstado(estado);
        var actualizado = usuarioRepository.save(usuario);
        auditoriaService.registrar("CAMBIAR_ESTADO_USUARIO", "administracion", "Usuario", id, estado.name());
        return autenticacionService.toResponse(actualizado);
    }

    @Transactional(readOnly = true)
    public Page<PublicacionResponse> publicacionesPendientes(Pageable pageable) {
        return publicacionRepository.findByEstado(EstadoPublicacion.PENDIENTE_REVISION, pageable)
                .map(publicacionService::toResponse);
    }

    public PublicacionResponse aprobarPublicacion(UUID id) {
        PublicacionResponse response = publicacionService.aprobar(id);
        auditoriaService.registrar("APROBAR_PUBLICACION", "administracion", "Publicacion", id, null);
        return response;
    }

    public PublicacionResponse rechazarPublicacion(UUID id, String motivo) {
        PublicacionResponse response = publicacionService.rechazar(id, motivo);
        auditoriaService.registrar("RECHAZAR_PUBLICACION", "administracion", "Publicacion", id, motivo);
        return response;
    }
}
