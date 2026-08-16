package com.foodlink.app.auth.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Date;
import java.util.Map;
import java.util.UUID;

@Service
public class JwtService {

    private final SecretKey clave;
    private final long ttlMinutos;

    public JwtService(@Value("${app.jwt.secret}") String secret,
                      @Value("${app.jwt.access-token-ttl-minutes}") long ttlMinutos) {
        this.clave = Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8));
        this.ttlMinutos = ttlMinutos;
    }

    public String generarToken(UsuarioPrincipal principal) {
        Instant ahora = Instant.now();
        return Jwts.builder()
                .subject(principal.getId().toString())
                .claims(Map.of(
                        "username", principal.getUsername(),
                        "roles", principal.getAuthorities().stream().map(Object::toString).toList()
                ))
                .issuedAt(Date.from(ahora))
                .expiration(Date.from(ahora.plus(ttlMinutos, ChronoUnit.MINUTES)))
                .signWith(clave)
                .compact();
    }

    public UUID extraerUsuarioId(String token) {
        return UUID.fromString(extraerClaims(token).getSubject());
    }

    public boolean esValido(String token, UsuarioPrincipal principal) {
        Claims claims = extraerClaims(token);
        return claims.getSubject().equals(principal.getId().toString())
                && claims.getExpiration().after(new Date());
    }

    public long getTtlSegundos() {
        return ttlMinutos * 60;
    }

    private Claims extraerClaims(String token) {
        return Jwts.parser()
                .verifyWith(clave)
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }
}
