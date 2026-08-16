package com.foodlink.app.auth.service;

import com.foodlink.app.shared.exception.ReglaNegocioException;
import com.foodlink.app.auth.domain.TokenRefresh;
import com.foodlink.app.usuario.domain.Usuario;
import com.foodlink.app.auth.repository.TokenRefrescoRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Base64;

@Service
@RequiredArgsConstructor
public class RefreshTokenService {

    private final TokenRefrescoRepository repository;
    private final SecureRandom secureRandom = new SecureRandom();

    @Value("${app.jwt.refresh-token-ttl-days}")
    private long ttlDias;

    @Transactional
    public TokenEmitido emitir(Usuario usuario) {
        String tokenPlano = generarTokenPlano();
        TokenRefresh token = new TokenRefresh();
        token.setUsuario(usuario);
        token.setTokenHash(hash(tokenPlano));
        token.setExpiraEn(Instant.now().plus(ttlDias, ChronoUnit.DAYS));
        repository.save(token);
        return new TokenEmitido(tokenPlano, usuario);
    }

    @Transactional
    public TokenEmitido rotar(String tokenPlano) {
        TokenRefresh actual = repository.findByTokenHashAndRevocadoEnIsNull(hash(tokenPlano))
                .orElseThrow(() -> new ReglaNegocioException("El token de refresco no es válido."));
        if (!actual.estaVigente()) {
            throw new ReglaNegocioException("El token de refresco expiró o fue revocado.");
        }
        actual.setRevocadoEn(Instant.now());
        repository.save(actual);
        return emitir(actual.getUsuario());
    }

    @Transactional
    public void revocar(String tokenPlano) {
        repository.findByTokenHashAndRevocadoEnIsNull(hash(tokenPlano))
                .ifPresent(token -> {
                    token.setRevocadoEn(Instant.now());
                    repository.save(token);
                });
    }

    private String generarTokenPlano() {
        byte[] bytes = new byte[48];
        secureRandom.nextBytes(bytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }

    private String hash(String valor) {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] result = digest.digest(valor.getBytes(StandardCharsets.UTF_8));
            return java.util.HexFormat.of().formatHex(result);
        } catch (NoSuchAlgorithmException ex) {
            throw new IllegalStateException("SHA-256 no está disponible", ex);
        }
    }

    public record TokenEmitido(String tokenPlano, Usuario usuario) {
    }
}
