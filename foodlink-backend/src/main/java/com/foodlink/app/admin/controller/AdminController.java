package com.foodlink.app.admin.controller;

import com.foodlink.app.admin.dto.CambiarEstadoUsuarioRequest;
import com.foodlink.app.admin.dto.DashboardResponse;
import com.foodlink.app.admin.dto.RechazarPublicacionRequest;
import com.foodlink.app.admin.service.AdminService;
import com.foodlink.app.shared.response.ApiResponse;
import com.foodlink.app.shared.response.PaginaResponse;
import com.foodlink.app.usuario.dto.UsuarioResponse;
import com.foodlink.app.publicacion.dto.PublicacionResponse;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.RequestParam;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin")
@RequiredArgsConstructor
@PreAuthorize("hasRole('ADMINISTRADOR')")
public class AdminController {

    private final AdminService service;

    @GetMapping("/dashboard")
    public ResponseEntity<ApiResponse<DashboardResponse>> dashboard() {
        return ResponseEntity.ok(ApiResponse.exito("Dashboard obtenido.", service.dashboard()));
    }



    @GetMapping("/usuarios")
    public ResponseEntity<ApiResponse<PaginaResponse<UsuarioResponse>>> usuarios(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        var pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "fechaCreacion"));
        return ResponseEntity.ok(ApiResponse.exito(
                "Usuarios obtenidos.", PaginaResponse.desde(service.listarUsuarios(pageable))));
    }

    @PatchMapping("/usuarios/{id}/estado")
    public ResponseEntity<ApiResponse<UsuarioResponse>> cambiarEstado(
            @PathVariable UUID id, @Valid @RequestBody CambiarEstadoUsuarioRequest request) {
        return ResponseEntity.ok(ApiResponse.exito(
                "Estado de usuario actualizado.", service.cambiarEstadoUsuario(id, request.estado())));
    }

    @GetMapping("/publicaciones/pendientes")
    public ResponseEntity<ApiResponse<PaginaResponse<PublicacionResponse>>> pendientes(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        var pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.ASC, "fechaCreacion"));
        return ResponseEntity.ok(ApiResponse.exito(
                "Publicaciones pendientes.", PaginaResponse.desde(service.publicacionesPendientes(pageable))));
    }

    @PatchMapping("/publicaciones/{id}/aprobar")
    public ResponseEntity<ApiResponse<PublicacionResponse>> aprobar(@PathVariable UUID id) {
        return ResponseEntity.ok(ApiResponse.exito("Publicación aprobada.", service.aprobarPublicacion(id)));
    }

    @PatchMapping("/publicaciones/{id}/rechazar")
    public ResponseEntity<ApiResponse<PublicacionResponse>> rechazar(
            @PathVariable UUID id, @Valid @RequestBody RechazarPublicacionRequest request) {
        return ResponseEntity.ok(ApiResponse.exito(
                "Publicación rechazada.", service.rechazarPublicacion(id, request.motivo())));
    }
}
