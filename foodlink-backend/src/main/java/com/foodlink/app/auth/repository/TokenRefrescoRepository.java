package com.foodlink.app.auth.repository;

import com.foodlink.app.auth.domain.TokenRefresh;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;
import java.util.UUID;

public interface TokenRefrescoRepository extends JpaRepository<TokenRefresh, UUID> {
    Optional<TokenRefresh> findByTokenHashAndRevocadoEnIsNull(String tokenHash);
}
