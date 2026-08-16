package com.foodlink.app.publicacion.repository.specification;

import com.foodlink.app.publicacion.domain.EstadoPublicacion;
import com.foodlink.app.publicacion.domain.Publicacion;
import jakarta.persistence.criteria.Predicate;
import org.springframework.data.jpa.domain.Specification;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

public final class PublicacionSpecification {

    private PublicacionSpecification() {
    }

    public static Specification<Publicacion> buscarDisponibles(
            List<EstadoPublicacion> estados,
            Instant ahora,
            String texto,
            UUID categoriaId,
            String distrito
    ) {
        return (root, query, criteriaBuilder) -> {

            List<Predicate> condiciones = new ArrayList<>();

            // Estado permitido
            if (estados != null && !estados.isEmpty()) {
                condiciones.add(
                        root.get("estado").in(estados)
                );
            }

            // No vencida
            condiciones.add(
                    criteriaBuilder.greaterThan(
                            root.get("fechaVencimiento"),
                            ahora
                    )
            );

            // Cantidad disponible
            condiciones.add(
                    criteriaBuilder.greaterThan(
                            root.get("cantidadDisponible"),
                            0
                    )
            );

            // Búsqueda por título
            if (texto != null && !texto.isBlank()) {
                String patron = "%" + texto.trim().toLowerCase() + "%";

                condiciones.add(
                        criteriaBuilder.like(
                                criteriaBuilder.lower(
                                        root.get("titulo")
                                ),
                                patron
                        )
                );
            }

            // Filtro por categoría
            if (categoriaId != null) {
                condiciones.add(
                        criteriaBuilder.equal(
                                root.get("categoria").get("id"),
                                categoriaId
                        )
                );
            }

            // Filtro por distrito
            if (distrito != null && !distrito.isBlank()) {
                condiciones.add(
                        criteriaBuilder.equal(
                                criteriaBuilder.lower(
                                        root.get("distrito")
                                ),
                                distrito.trim().toLowerCase()
                        )
                );
            }

            return criteriaBuilder.and(
                    condiciones.toArray(Predicate[]::new)
            );
        };
    }
}