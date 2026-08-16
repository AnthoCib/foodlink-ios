package com.foodlink.app.usuario.repository;

import com.foodlink.app.usuario.domain.Usuario;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Optional;
import java.util.UUID;

public interface UsuarioRepository extends JpaRepository<Usuario, UUID> {
    boolean existsByUsernameIgnoreCase(String username);
    boolean existsByCorreoIgnoreCase(String correo);
    boolean existsByCorreoIgnoreCaseAndIdNot(String correo, UUID id);

    @Query("select u from Usuario u where lower(u.username) = lower(:identificador) or lower(u.correo) = lower(:identificador)")
    Optional<Usuario> buscarPorIdentificador(@Param("identificador") String identificador);
}
