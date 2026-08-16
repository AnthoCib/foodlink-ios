package com.foodlink.app.admin.dto;

public record DashboardResponse(
        long usuarios,
        long publicacionesDisponibles,
        long publicacionesPendientes,
        long solicitudesPendientes,
        long reservasActivas,
        long entregasCompletadas,
        long beneficiariosImpactados
) {
}
