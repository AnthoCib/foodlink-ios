package com.foodlink.app.publicacion.controller;

import com.foodlink.app.shared.response.ApiResponse;
import com.foodlink.app.shared.response.PaginaResponse;
import com.foodlink.app.publicacion.dto.PublicacionRequest;
import com.foodlink.app.publicacion.dto.PublicacionCercanaResponse;
import com.foodlink.app.publicacion.dto.PublicacionResponse;
import com.foodlink.app.publicacion.service.PublicacionService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/publicaciones")
@RequiredArgsConstructor
public class PublicacionController {

    private final PublicacionService service;

    @PostMapping
    @PreAuthorize("hasRole('DONANTE')")
    public ResponseEntity<ApiResponse<PublicacionResponse>> crear(@Valid @RequestBody PublicacionRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.exito("Publicación creada y enviada a revisión.", service.crear(request)));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('DONANTE')")
    public ResponseEntity<ApiResponse<PublicacionResponse>> actualizar(
            @PathVariable UUID id, @Valid @RequestBody PublicacionRequest request) {
        return ResponseEntity.ok(ApiResponse.exito("Publicación actualizada.", service.actualizar(id, request)));
    }

    @GetMapping
    public ResponseEntity<ApiResponse<PaginaResponse<PublicacionResponse>>> listar(
            @RequestParam(required = false) String texto,
            @RequestParam(required = false) UUID categoriaId,
            @RequestParam(required = false) String distrito,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        var pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "fechaCreacion"));
        return ResponseEntity.ok(ApiResponse.exito(
                "Publicaciones disponibles.", PaginaResponse.desde(service.listarDisponibles(texto, categoriaId, distrito, pageable))));
    }

    @GetMapping("/cercanas")
    public ResponseEntity<ApiResponse<List<PublicacionCercanaResponse>>> cercanas(
            @RequestParam double latitud,
            @RequestParam double longitud,
            @RequestParam(defaultValue = "10000") double radioMetros,
            @RequestParam(required = false) UUID categoriaId) {
        return ResponseEntity.ok(ApiResponse.exito(
                "Publicaciones cercanas.", service.buscarCercanas(latitud, longitud, radioMetros, categoriaId)));
    }

    @GetMapping("/mias")
    @PreAuthorize("hasRole('DONANTE')")
    public ResponseEntity<ApiResponse<PaginaResponse<PublicacionResponse>>> mias(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        var pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "fechaCreacion"));
        return ResponseEntity.ok(ApiResponse.exito("Mis publicaciones.", PaginaResponse.desde(service.listarMias(pageable))));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<PublicacionResponse>> obtener(@PathVariable UUID id) {
        return ResponseEntity.ok(ApiResponse.exito("Detalle de publicación.", service.obtener(id)));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('DONANTE')")
    public ResponseEntity<ApiResponse<Void>> cancelar(@PathVariable UUID id) {
        service.cancelar(id);
        return ResponseEntity.ok(ApiResponse.exito("Publicación cancelada.", null));
    }
}
