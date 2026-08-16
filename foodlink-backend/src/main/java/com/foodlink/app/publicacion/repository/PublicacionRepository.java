package com.foodlink.app.publicacion.repository;

import com.foodlink.app.publicacion.domain.EstadoPublicacion;
import com.foodlink.app.publicacion.domain.Publicacion;
import jakarta.persistence.LockModeType;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface PublicacionRepository
        extends JpaRepository<Publicacion, UUID>,
                JpaSpecificationExecutor<Publicacion> {

    Page<Publicacion> findByDonante_Id(
            UUID donanteId,
            Pageable pageable
    );

    Page<Publicacion> findByEstado(
            EstadoPublicacion estado,
            Pageable pageable
    );

    List<Publicacion> findByEstadoInAndFechaVencimientoBefore(
            List<EstadoPublicacion> estados,
            Instant ahora
    );

    /*
     * Método generado por Spring Data.
     * No utiliza JPQL escrito manualmente.
     */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    Optional<Publicacion> findFirstById(UUID id);

    long countByEstado(EstadoPublicacion estado);

    /*
     * Esta consulta es SQL nativo, no JPQL.
     * Se mantiene porque usa funciones específicas de PostGIS.
     */
    @Query(value = """
            SELECT
                p.id AS id,
                p.titulo AS titulo,
                c.nombre AS categoria,
                u.nombre AS "unidadMedida",
                p.cantidad_disponible AS "cantidadDisponible",
                p.imagen_url AS "imagenUrl",
                p.distrito AS distrito,
                p.latitud AS latitud,
                p.longitud AS longitud,
                p.fecha_vencimiento AS "fechaVencimiento",
                foodlink.ST_Distance(
                    p.ubicacion,
                    foodlink.ST_SetSRID(
                        foodlink.ST_MakePoint(
                            :longitud,
                            :latitud
                        ),
                        4326
                    )::foodlink.geography
                ) AS "distanciaMetros"
            FROM donaciones.publicaciones p
            INNER JOIN catalogo.categorias_alimento c
                ON c.id = p.categoria_id
            INNER JOIN catalogo.unidades_medida u
                ON u.id = p.unidad_medida_id
            WHERE p.estado IN (
                'DISPONIBLE',
                'PARCIALMENTE_RESERVADA'
            )
              AND p.fecha_vencimiento > CURRENT_TIMESTAMP
              AND p.cantidad_disponible > 0
              AND (
                    :categoriaId IS NULL
                    OR p.categoria_id = :categoriaId
              )
              AND foodlink.ST_DWithin(
                    p.ubicacion,
                    foodlink.ST_SetSRID(
                        foodlink.ST_MakePoint(
                            :longitud,
                            :latitud
                        ),
                        4326
                    )::foodlink.geography,
                    :radioMetros
              )
            ORDER BY "distanciaMetros" ASC
            """, nativeQuery = true)
    List<PublicacionCercanaProjection> buscarCercanas(
            @Param("latitud") Double latitud,
            @Param("longitud") Double longitud,
            @Param("radioMetros") Double radioMetros,
            @Param("categoriaId") UUID categoriaId
    );
}