package com.foodlink.app.notificacion.controller;

import com.foodlink.app.shared.response.ApiResponse;
import com.foodlink.app.shared.response.PaginaResponse;
import com.foodlink.app.notificacion.dto.NotificacionResponse;
import com.foodlink.app.notificacion.service.NotificacionService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/notificaciones")
@RequiredArgsConstructor
public class NotificacionController {

    private final NotificacionService service;

    @GetMapping
    public ResponseEntity<ApiResponse<PaginaResponse<NotificacionResponse>>> listar(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        var pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "fechaCreacion"));
        return ResponseEntity.ok(ApiResponse.exito(
                "Notificaciones obtenidas.", PaginaResponse.desde(service.listarMias(pageable))));
    }

    @GetMapping("/no-leidas")
    public ResponseEntity<ApiResponse<Map<String, Long>>> contarNoLeidas() {
        return ResponseEntity.ok(ApiResponse.exito("Conteo obtenido.", Map.of("cantidad", service.contarNoLeidas())));
    }

    @PatchMapping("/{id}/leer")
    public ResponseEntity<ApiResponse<NotificacionResponse>> leer(@PathVariable UUID id) {
        return ResponseEntity.ok(ApiResponse.exito("Notificación marcada como leída.", service.marcarLeida(id)));
    }
}
