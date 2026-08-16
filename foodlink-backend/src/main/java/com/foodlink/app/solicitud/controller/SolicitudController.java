package com.foodlink.app.solicitud.controller;

import com.foodlink.app.shared.response.ApiResponse;
import com.foodlink.app.shared.response.PaginaResponse;
import com.foodlink.app.solicitud.dto.SolicitudRequest;
import com.foodlink.app.solicitud.dto.RechazarSolicitudRequest;
import com.foodlink.app.solicitud.dto.ReservaResponse;
import com.foodlink.app.solicitud.dto.SolicitudResponse;
import com.foodlink.app.solicitud.service.SolicitudService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1")
@RequiredArgsConstructor
public class SolicitudController {

    private final SolicitudService service;

    @PostMapping("/publicaciones/{publicacionId}/solicitudes")
    @PreAuthorize("hasRole('RECEPTOR')")
    public ResponseEntity<ApiResponse<SolicitudResponse>> crear(
            @PathVariable UUID publicacionId, @Valid @RequestBody SolicitudRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.exito("Solicitud enviada.", service.crear(publicacionId, request)));
    }

    @GetMapping("/solicitudes/mias")
    @PreAuthorize("hasRole('RECEPTOR')")
    public ResponseEntity<ApiResponse<PaginaResponse<SolicitudResponse>>> mias(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        var pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "fechaCreacion"));
        return ResponseEntity.ok(ApiResponse.exito("Mis solicitudes.", PaginaResponse.desde(service.mias(pageable))));
    }

    @GetMapping("/solicitudes/recibidas")
    @PreAuthorize("hasRole('DONANTE')")
    public ResponseEntity<ApiResponse<PaginaResponse<SolicitudResponse>>> recibidas(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        var pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "fechaCreacion"));
        return ResponseEntity.ok(ApiResponse.exito("Solicitudes recibidas.", PaginaResponse.desde(service.recibidas(pageable))));
    }

    @PatchMapping("/solicitudes/{id}/aceptar")
    @PreAuthorize("hasRole('DONANTE')")
    public ResponseEntity<ApiResponse<ReservaResponse>> aceptar(@PathVariable UUID id) {
        return ResponseEntity.ok(ApiResponse.exito("Solicitud aceptada y reserva creada.", service.aceptar(id)));
    }

    @PatchMapping("/solicitudes/{id}/rechazar")
    @PreAuthorize("hasRole('DONANTE')")
    public ResponseEntity<ApiResponse<SolicitudResponse>> rechazar(
            @PathVariable UUID id, @Valid @RequestBody RechazarSolicitudRequest request) {
        return ResponseEntity.ok(ApiResponse.exito("Solicitud rechazada.", service.rechazar(id, request.motivo())));
    }

    @PatchMapping("/solicitudes/{id}/cancelar")
    @PreAuthorize("hasRole('RECEPTOR')")
    public ResponseEntity<ApiResponse<Void>> cancelar(@PathVariable UUID id) {
        service.cancelar(id);
        return ResponseEntity.ok(ApiResponse.exito("Solicitud cancelada.", null));
    }

    @GetMapping("/reservas/mias")
    public ResponseEntity<ApiResponse<PaginaResponse<ReservaResponse>>> reservas(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        var pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "fechaCreacion"));
        return ResponseEntity.ok(ApiResponse.exito("Reservas obtenidas.", PaginaResponse.desde(service.reservasMias(pageable))));
    }
}
