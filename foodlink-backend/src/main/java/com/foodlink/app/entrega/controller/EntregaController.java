package com.foodlink.app.entrega.controller;

import com.foodlink.app.shared.response.ApiResponse;
import com.foodlink.app.shared.response.PaginaResponse;
import com.foodlink.app.entrega.dto.ConfirmarReceptorRequest;
import com.foodlink.app.entrega.dto.EntregaRequest;
import com.foodlink.app.entrega.dto.EntregaResponse;
import com.foodlink.app.entrega.service.EntregaService;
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
public class EntregaController {

    private final EntregaService service;

    @PostMapping("/reservas/{reservaId}/entrega")
    @PreAuthorize("hasRole('DONANTE')")
    public ResponseEntity<ApiResponse<EntregaResponse>> crear(
            @PathVariable UUID reservaId, @Valid @RequestBody EntregaRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.exito("Entrega programada.", service.crear(reservaId, request)));
    }

    @PatchMapping("/entregas/{id}/confirmar-donante")
    @PreAuthorize("hasRole('DONANTE')")
    public ResponseEntity<ApiResponse<EntregaResponse>> confirmarDonante(@PathVariable UUID id) {
        return ResponseEntity.ok(ApiResponse.exito("Entrega confirmada por el donante.", service.confirmarDonante(id)));
    }

    @PatchMapping("/entregas/{id}/confirmar-receptor")
    @PreAuthorize("hasRole('RECEPTOR')")
    public ResponseEntity<ApiResponse<EntregaResponse>> confirmarReceptor(
            @PathVariable UUID id, @Valid @RequestBody ConfirmarReceptorRequest request) {
        return ResponseEntity.ok(ApiResponse.exito("Entrega confirmada por el receptor.",
                service.confirmarReceptor(id, request.beneficiariosReales())));
    }

    @GetMapping("/entregas/mias")
    public ResponseEntity<ApiResponse<PaginaResponse<EntregaResponse>>> mias(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        var pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "fechaCreacion"));
        return ResponseEntity.ok(ApiResponse.exito("Entregas obtenidas.", PaginaResponse.desde(service.listarMias(pageable))));
    }

    @GetMapping("/entregas/{id}")
    public ResponseEntity<ApiResponse<EntregaResponse>> obtener(@PathVariable UUID id) {
        return ResponseEntity.ok(ApiResponse.exito("Entrega obtenida.", service.obtener(id)));
    }
}
