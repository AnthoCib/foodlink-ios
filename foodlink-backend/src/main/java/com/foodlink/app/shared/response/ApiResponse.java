package com.foodlink.app.shared.response;

import org.slf4j.MDC;

import java.time.Instant;
import java.util.List;

public record ApiResponse<T>(
        boolean exito,
        String mensaje,
        T datos,
        List<CampoError> errores,
        Instant fecha,
        String trazaId
) {
    public static <T> ApiResponse<T> exito(String mensaje, T datos) {
        return new ApiResponse<>(true, mensaje, datos, List.of(), Instant.now(), trazaActual());
    }

    public static ApiResponse<Void> error(String mensaje, List<CampoError> errores) {
        return new ApiResponse<>(false, mensaje, null, errores, Instant.now(), trazaActual());
    }

    private static String trazaActual() {
        return MDC.get("correlationId");
    }
}
