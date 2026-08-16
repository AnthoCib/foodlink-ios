package com.foodlink.app.unidadmedida.controller;

import com.foodlink.app.shared.response.ApiResponse;
import com.foodlink.app.shared.response.PaginaResponse;
import com.foodlink.app.unidadmedida.dto.UnidadMedidaRequest;
import com.foodlink.app.unidadmedida.dto.UnidadMedidaResponse;
import com.foodlink.app.unidadmedida.service.UnidadMedidaService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/unidades-medida")
@RequiredArgsConstructor
public class UnidadMedidaController {

    private final UnidadMedidaService service;

    @GetMapping
    public ResponseEntity<ApiResponse<PaginaResponse<UnidadMedidaResponse>>> listar(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        var pagina = service.listar(PageRequest.of(page, size, Sort.by("nombre")));
        return ResponseEntity.ok(ApiResponse.exito("Unidades de medida obtenidas.", PaginaResponse.desde(pagina)));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<UnidadMedidaResponse>> buscarPorId(@PathVariable UUID id) {
        return ResponseEntity.ok(ApiResponse.exito("Unidad de medida obtenida.", service.obtenerPorId(id)));
    }

    @PostMapping
    @PreAuthorize("hasRole('ADMINISTRADOR')")
    public ResponseEntity<ApiResponse<UnidadMedidaResponse>> registrar(@Valid @RequestBody UnidadMedidaRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.exito("Unidad de medida creada.", service.crear(request)));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMINISTRADOR')")
    public ResponseEntity<ApiResponse<UnidadMedidaResponse>> actualizar(
            @PathVariable UUID id, @Valid @RequestBody UnidadMedidaRequest request) {
        return ResponseEntity.ok(ApiResponse.exito("Unidad de medida actualizada.", service.actualizar(id, request)));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMINISTRADOR')")
    public ResponseEntity<ApiResponse<Void>> eliminar(@PathVariable UUID id) {
        service.eliminar(id);
        return ResponseEntity.ok(ApiResponse.exito("Unidad de medida desactivada.", null));
    }
}
