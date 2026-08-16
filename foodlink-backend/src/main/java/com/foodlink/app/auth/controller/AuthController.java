package com.foodlink.app.auth.controller;

import com.foodlink.app.shared.response.ApiResponse;
import com.foodlink.app.shared.security.SecurityUtils;
import com.foodlink.app.auth.dto.LoginResponse;
import com.foodlink.app.auth.dto.LoginRequest;
import com.foodlink.app.auth.dto.RefreshRequest;
import com.foodlink.app.auth.dto.RegistroRequest;
import com.foodlink.app.usuario.dto.UsuarioResponse;
import com.foodlink.app.auth.service.AuthService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/autenticacion")
@RequiredArgsConstructor
public class AuthController {

    private final AuthService service;

    @PostMapping("/registro")
    public ResponseEntity<ApiResponse<UsuarioResponse>> registrar(@Valid @RequestBody RegistroRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.exito("Usuario registrado correctamente.", service.registrar(request)));
    }

    @PostMapping("/login")
    public ResponseEntity<ApiResponse<LoginResponse>> login(@Valid @RequestBody LoginRequest request) {
        return ResponseEntity.ok(ApiResponse.exito("Inicio de sesión correcto.", service.login(request)));
    }

    @PostMapping("/refresh")
    public ResponseEntity<ApiResponse<LoginResponse>> refrescar(@Valid @RequestBody RefreshRequest request) {
        return ResponseEntity.ok(ApiResponse.exito("Sesión renovada.", service.refrescar(request.tokenRefresco())));
    }

    @PostMapping("/logout")
    public ResponseEntity<ApiResponse<Void>> logout(@Valid @RequestBody RefreshRequest request) {
        service.cerrarSesion(request.tokenRefresco());
        return ResponseEntity.ok(ApiResponse.exito("Sesión cerrada.", null));
    }

    @GetMapping("/me")
    public ResponseEntity<ApiResponse<UsuarioResponse>> me() {
        return ResponseEntity.ok(ApiResponse.exito(
                "Perfil obtenido.", service.obtenerUsuarioActual(SecurityUtils.usuarioIdActual())));
    }
}
