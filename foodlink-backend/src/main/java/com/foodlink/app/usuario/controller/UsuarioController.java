package com.foodlink.app.usuario.controller;

import com.foodlink.app.shared.response.ApiResponse;
import com.foodlink.app.usuario.dto.UsuarioRequest;
import com.foodlink.app.usuario.dto.UsuarioResponse;
import com.foodlink.app.usuario.service.UsuarioService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/usuarios")
@RequiredArgsConstructor
public class UsuarioController {

    private final UsuarioService service;

    @GetMapping("/me")
    public ResponseEntity<ApiResponse<UsuarioResponse>> obtenerPerfil() {
        return ResponseEntity.ok(ApiResponse.exito("Perfil obtenido.", service.obtenerPerfilActual()));
    }

    @PutMapping("/me")
    public ResponseEntity<ApiResponse<UsuarioResponse>> actualizarPerfil(
            @Valid @RequestBody UsuarioRequest request) {
        return ResponseEntity.ok(ApiResponse.exito(
                "Perfil actualizado.", service.actualizarPerfilActual(request)));
    }
}
