package com.foodlink.app.shared.security;

import com.foodlink.app.auth.security.UsuarioPrincipal;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;

import java.util.Optional;
import java.util.UUID;

public final class SecurityUtils {

    private SecurityUtils() {
    }

    public static UUID usuarioIdActual() {
        return principalActual()
                .map(UsuarioPrincipal::getId)
                .orElseThrow(() -> new IllegalStateException("No existe un usuario autenticado."));
    }

    public static Optional<UsuarioPrincipal> principalActual() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication == null || !(authentication.getPrincipal() instanceof UsuarioPrincipal principal)) {
            return Optional.empty();
        }
        return Optional.of(principal);
    }
}
