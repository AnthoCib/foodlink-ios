package com.foodlink.app.auth.security;

import com.foodlink.app.shared.exception.RecursoNoEncontradoException;
import com.foodlink.app.usuario.domain.EstadoUsuario;
import com.foodlink.app.usuario.domain.Usuario;
import com.foodlink.app.usuario.repository.UsuarioRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

@Service
@RequiredArgsConstructor
public class CustomUserDetailsService implements UserDetailsService {

    private final UsuarioRepository usuarioRepository;

    @Override
    @Transactional(readOnly = true)
    public UserDetails loadUserByUsername(String identificador) throws UsernameNotFoundException {
        Usuario usuario = usuarioRepository.buscarPorIdentificador(identificador)
                .orElseThrow(() -> new UsernameNotFoundException("Credenciales inválidas"));
        return convertir(usuario);
    }

    @Transactional(readOnly = true)
    public UsuarioPrincipal cargarPorId(UUID id) {
        Usuario usuario = usuarioRepository.findById(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("Usuario no encontrado."));
        return convertir(usuario);
    }

    public UsuarioPrincipal convertir(Usuario usuario) {
        var autoridades = usuario.getRoles().stream()
                .map(rol -> new SimpleGrantedAuthority("ROLE_" + rol.getCodigo().name()))
                .toList();
        return new UsuarioPrincipal(
                usuario.getId(),
                usuario.getUsername(),
                usuario.getContrasenaHash(),
                usuario.getEstado() == EstadoUsuario.ACTIVO,
                autoridades
        );
    }
}
