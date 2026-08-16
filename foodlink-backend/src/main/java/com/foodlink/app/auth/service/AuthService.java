package com.foodlink.app.auth.service;

import com.foodlink.app.shared.exception.ConflictoException;
import com.foodlink.app.shared.exception.RecursoNoEncontradoException;
import com.foodlink.app.auth.dto.LoginResponse;
import com.foodlink.app.auth.dto.LoginRequest;
import com.foodlink.app.auth.dto.RegistroRequest;
import com.foodlink.app.usuario.dto.UsuarioResponse;
import com.foodlink.app.usuario.domain.EstadoUsuario;
import com.foodlink.app.usuario.domain.Rol;
import com.foodlink.app.usuario.domain.RolCodigo;
import com.foodlink.app.usuario.domain.Usuario;
import com.foodlink.app.usuario.repository.RolRepository;
import com.foodlink.app.usuario.repository.UsuarioRepository;
import com.foodlink.app.auth.security.CustomUserDetailsService;
import com.foodlink.app.auth.security.JwtService;
import com.foodlink.app.auth.security.UsuarioPrincipal;
import lombok.RequiredArgsConstructor;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.Locale;
import java.util.Set;

@Service
@RequiredArgsConstructor
public class AuthService {

    private final UsuarioRepository usuarioRepository;
    private final RolRepository rolRepository;
    private final PasswordEncoder passwordEncoder;
    private final AuthenticationManager authenticationManager;
    private final CustomUserDetailsService userDetailsService;
    private final JwtService jwtService;
    private final RefreshTokenService tokenRefrescoService;

    @Transactional
    public UsuarioResponse registrar(RegistroRequest request) {
        if (request.tipoUsuario() == RolCodigo.ADMINISTRADOR) {
            throw new ConflictoException("No se puede registrar un administrador desde este endpoint.");
        }
        String username = request.username().trim().toLowerCase(Locale.ROOT);
        String correo = request.correo().trim().toLowerCase(Locale.ROOT);
        if (usuarioRepository.existsByUsernameIgnoreCase(username)) {
            throw new ConflictoException("El username ya está registrado.");
        }
        if (usuarioRepository.existsByCorreoIgnoreCase(correo)) {
            throw new ConflictoException("El correo ya está registrado.");
        }

        Rol rol = rolRepository.findByCodigo(request.tipoUsuario())
                .orElseThrow(() -> new RecursoNoEncontradoException("Rol no encontrado."));

        Usuario usuario = new Usuario();
        usuario.setUsername(username);
        usuario.setCorreo(correo);
        usuario.setContrasenaHash(passwordEncoder.encode(request.contrasena()));
        usuario.setNombres(request.nombres().trim());
        usuario.setEstado(EstadoUsuario.ACTIVO);
        usuario.setRoles(new java.util.HashSet<>(Set.of(rol)));
        return toResponse(usuarioRepository.save(usuario));
    }

    @Transactional
    public LoginResponse login(LoginRequest request) {
        var authentication = authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(request.identificador(), request.contrasena()));
        UsuarioPrincipal principal = (UsuarioPrincipal) authentication.getPrincipal();
        Usuario usuario = usuarioRepository.findById(principal.getId())
                .orElseThrow(() -> new RecursoNoEncontradoException("Usuario no encontrado."));
        usuario.setUltimoLogin(Instant.now());
        usuarioRepository.save(usuario);

        String accessToken = jwtService.generarToken(principal);
        var refresh = tokenRefrescoService.emitir(usuario);
        return new LoginResponse("Bearer", accessToken, refresh.tokenPlano(), jwtService.getTtlSegundos(), toResponse(usuario));
    }

    @Transactional
    public LoginResponse refrescar(String tokenRefresco) {
        var nuevo = tokenRefrescoService.rotar(tokenRefresco);
        UsuarioPrincipal principal = userDetailsService.cargarPorId(nuevo.usuario().getId());
        String accessToken = jwtService.generarToken(principal);
        return new LoginResponse("Bearer", accessToken, nuevo.tokenPlano(), jwtService.getTtlSegundos(), toResponse(nuevo.usuario()));
    }

    public void cerrarSesion(String tokenRefresco) {
        tokenRefrescoService.revocar(tokenRefresco);
    }

    @Transactional(readOnly = true)
    public UsuarioResponse obtenerUsuarioActual(java.util.UUID id) {
        Usuario usuario = usuarioRepository.findById(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("Usuario no encontrado."));
        return toResponse(usuario);
    }

    public UsuarioResponse toResponse(Usuario usuario) {
        return new UsuarioResponse(
                usuario.getId(),
                usuario.getUsername(),
                usuario.getCorreo(),
                usuario.getNombres(),
                usuario.getEstado(),
                usuario.getRoles().stream().map(Rol::getCodigo).collect(java.util.stream.Collectors.toSet()),
                usuario.getFechaCreacion()
        );
    }
}
