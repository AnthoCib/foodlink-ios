package com.foodlink.app.usuario.service;

import com.foodlink.app.shared.exception.ConflictoException;
import com.foodlink.app.shared.exception.RecursoNoEncontradoException;
import com.foodlink.app.shared.security.SecurityUtils;
import com.foodlink.app.usuario.domain.Rol;
import com.foodlink.app.usuario.domain.Usuario;
import com.foodlink.app.usuario.dto.UsuarioRequest;
import com.foodlink.app.usuario.dto.UsuarioResponse;
import com.foodlink.app.usuario.repository.UsuarioRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Locale;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class UsuarioService {

    private final UsuarioRepository repository;

    @Transactional(readOnly = true)
    public UsuarioResponse obtenerPerfilActual() {
        return toResponse(buscar(SecurityUtils.usuarioIdActual()));
    }

    @Transactional
    public UsuarioResponse actualizarPerfilActual(UsuarioRequest request) {
        UUID usuarioId = SecurityUtils.usuarioIdActual();
        Usuario usuario = buscar(usuarioId);
        String correo = request.correo().trim().toLowerCase(Locale.ROOT);

        if (repository.existsByCorreoIgnoreCaseAndIdNot(correo, usuarioId)) {
            throw new ConflictoException("El correo ya se encuentra registrado.");
        }

        usuario.setNombres(request.nombres().trim());
        usuario.setCorreo(correo);
        return toResponse(repository.save(usuario));
    }

    private Usuario buscar(UUID id) {
        return repository.findById(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("Usuario no encontrado."));
    }

    private UsuarioResponse toResponse(Usuario usuario) {
        return new UsuarioResponse(
                usuario.getId(),
                usuario.getUsername(),
                usuario.getCorreo(),
                usuario.getNombres(),
                usuario.getEstado(),
                usuario.getRoles().stream().map(Rol::getCodigo).collect(Collectors.toSet()),
                usuario.getFechaCreacion()
        );
    }
}
