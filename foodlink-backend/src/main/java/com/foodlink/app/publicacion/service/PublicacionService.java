package com.foodlink.app.publicacion.service;

import com.foodlink.app.categoria.domain.Categoria;
import com.foodlink.app.unidadmedida.domain.UnidadMedida;
import com.foodlink.app.categoria.repository.CategoriaRepository;
import com.foodlink.app.unidadmedida.repository.UnidadMedidaRepository;
import com.foodlink.app.shared.exception.RecursoNoEncontradoException;
import com.foodlink.app.shared.exception.ReglaNegocioException;
import com.foodlink.app.shared.security.SecurityUtils;
import com.foodlink.app.usuario.domain.Usuario;
import com.foodlink.app.usuario.repository.UsuarioRepository;
import com.foodlink.app.publicacion.dto.PublicacionRequest;
import com.foodlink.app.publicacion.dto.PublicacionCercanaResponse;
import com.foodlink.app.publicacion.dto.PublicacionResponse;
import com.foodlink.app.publicacion.domain.EstadoPublicacion;
import com.foodlink.app.publicacion.domain.Publicacion;
import com.foodlink.app.publicacion.repository.PublicacionRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.env.Environment;
import org.springframework.core.env.Profiles;
import org.springframework.transaction.annotation.Transactional;
import com.foodlink.app.publicacion.repository.specification.PublicacionSpecification;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class PublicacionService {

    private final PublicacionRepository repository;
    private final UsuarioRepository usuarioRepository;
    private final CategoriaRepository categoriaRepository;
    private final UnidadMedidaRepository unidadRepository;
    private final Environment environment;

    @Value("${app.publicaciones.auto-aprobar:false}")
    private boolean autoAprobar;

    @Transactional
    public PublicacionResponse crear(PublicacionRequest request) {
        Usuario donante = usuarioRepository.findById(SecurityUtils.usuarioIdActual())
                .orElseThrow(() -> new RecursoNoEncontradoException("Usuario no encontrado."));
        Categoria categoria = categoriaRepository.findById(request.categoriaId())
                .filter(Categoria::isActivo)
                .orElseThrow(() -> new RecursoNoEncontradoException("Categoría no encontrada o inactiva."));
        UnidadMedida unidad = unidadRepository.findById(request.unidadMedidaId())
                .filter(UnidadMedida::isActivo)
                .orElseThrow(() -> new RecursoNoEncontradoException("Unidad de medida no encontrada o inactiva."));

        Publicacion entity = new Publicacion();
        entity.setDonante(donante);
        entity.setCategoria(categoria);
        entity.setUnidadMedida(unidad);
        entity.setTitulo(request.titulo().trim());
        entity.setDescripcion(request.descripcion().trim());
        entity.setCantidadTotal(request.cantidad());
        entity.setCantidadDisponible(request.cantidad());
        entity.setFechaVencimiento(request.fechaVencimiento());
        boolean autoAprobarDemo = autoAprobar && environment.acceptsProfiles(Profiles.of("local", "demo"));
        entity.setEstado(autoAprobarDemo ? EstadoPublicacion.DISPONIBLE : EstadoPublicacion.PENDIENTE_REVISION);
        entity.setImagenUrl(request.imagenUrl());
        entity.setDireccionRecojo(request.direccionRecojo().trim());
        entity.setDistrito(request.distrito().trim());
        entity.setLatitud(request.latitud());
        entity.setLongitud(request.longitud());
        return toResponse(repository.save(entity));
    }

    @Transactional
    public PublicacionResponse actualizar(UUID id, PublicacionRequest request) {
        Publicacion entity = buscar(id);
        validarPropietario(entity);
        validarEditable(entity);
        entity.setCategoria(categoriaRepository.findById(request.categoriaId())
                .orElseThrow(() -> new RecursoNoEncontradoException("Categoría no encontrada.")));
        entity.setUnidadMedida(unidadRepository.findById(request.unidadMedidaId())
                .orElseThrow(() -> new RecursoNoEncontradoException("Unidad de medida no encontrada.")));
        entity.setTitulo(request.titulo().trim());
        entity.setDescripcion(request.descripcion().trim());
        entity.setCantidadTotal(request.cantidad());
        entity.setCantidadDisponible(request.cantidad());
        entity.setFechaVencimiento(request.fechaVencimiento());
        entity.setImagenUrl(request.imagenUrl());
        entity.setDireccionRecojo(request.direccionRecojo().trim());
        entity.setDistrito(request.distrito().trim());
        entity.setLatitud(request.latitud());
        entity.setLongitud(request.longitud());
        entity.setEstado(EstadoPublicacion.PENDIENTE_REVISION);
        entity.setMotivoModeracion(null);
        return toResponse(repository.save(entity));
    }

    @Transactional(readOnly = true)
    public Page<PublicacionResponse> listarDisponibles(
            String texto,
            UUID categoriaId,
            String distrito,
            Pageable pageable
    ) {
        String textoNormalizado = normalizar(texto);
        String distritoNormalizado = normalizar(distrito);

        return repository.findAll(
                PublicacionSpecification.buscarDisponibles(
                        List.of(
                                EstadoPublicacion.DISPONIBLE,
                                EstadoPublicacion.PARCIALMENTE_RESERVADA
                        ),
                        Instant.now(),
                        textoNormalizado,
                        categoriaId,
                        distritoNormalizado
                ),
                pageable
        ).map(this::toPublicResponse);
    }

    @Transactional(readOnly = true)
    public Page<PublicacionResponse> listarMias(Pageable pageable) {
        return repository.findByDonante_Id(SecurityUtils.usuarioIdActual(), pageable).map(this::toResponse);
    }

    @Transactional(readOnly = true)
    public PublicacionResponse obtener(UUID id) {
        return toPublicResponse(buscar(id));
    }

    @Transactional(readOnly = true)
    public List<PublicacionCercanaResponse> buscarCercanas(double latitud, double longitud, double radioMetros, UUID categoriaId) {
        if (latitud < -90 || latitud > 90 || longitud < -180 || longitud > 180) {
            throw new ReglaNegocioException("Las coordenadas enviadas no son válidas.");
        }
        if (radioMetros <= 0 || radioMetros > 50000) {
            throw new ReglaNegocioException("El radio debe ser mayor que cero y máximo 50 km.");
        }
        return repository.buscarCercanas(latitud, longitud, radioMetros, categoriaId).stream()
                .map(p -> new PublicacionCercanaResponse(
                        p.getId(), 
                        p.getTitulo(), 
                        p.getCategoria(), 
                        p.getUnidadMedida(), 
                        p.getCantidadDisponible(),
                        p.getImagenUrl(), 
                        p.getDistrito(), aproximar(p.getLatitud()), aproximar(p.getLongitud()), 
                        p.getFechaVencimiento(),
                        p.getDistanciaMetros()))
                .toList();
    }

    @Transactional
    public void cancelar(UUID id) {
        Publicacion entity = buscar(id);
        validarPropietario(entity);
        entity.cancelar();
        repository.save(entity);
    }

    @Transactional
    public PublicacionResponse aprobar(UUID id) {
        Publicacion entity = buscar(id);
        entity.aprobar();
        return toResponse(repository.save(entity));
    }

    @Transactional
    public PublicacionResponse rechazar(UUID id, String motivo) {
        if (motivo == null || motivo.isBlank()) {
            throw new ReglaNegocioException("Debe indicar el motivo del rechazo.");
        }
        Publicacion entity = buscar(id);
        entity.rechazar(motivo.trim());
        return toResponse(repository.save(entity));
    }

    public Publicacion buscarEntidad(UUID id) {
        return buscar(id);
    }

    public PublicacionResponse toResponse(Publicacion p) {
        return new PublicacionResponse(
                p.getId(), p.getDonante().getId(), p.getDonante().getNombres(),
                p.getCategoria().getId(), p.getCategoria().getNombre(),
                p.getUnidadMedida().getId(), p.getUnidadMedida().getNombre(),
                p.getTitulo(), p.getDescripcion(), p.getCantidadTotal(), p.getCantidadDisponible(),
                p.getFechaVencimiento(), p.getEstado(), p.getImagenUrl(), p.getDireccionRecojo(), p.getDistrito(),
                p.getLatitud(), p.getLongitud(), p.getMotivoModeracion(), p.getFechaCreacion());
    }


    public PublicacionResponse toPublicResponse(Publicacion p) {
        return new PublicacionResponse(
                p.getId(), p.getDonante().getId(), p.getDonante().getNombres(),
                p.getCategoria().getId(), p.getCategoria().getNombre(),
                p.getUnidadMedida().getId(), p.getUnidadMedida().getNombre(),
                p.getTitulo(), p.getDescripcion(), p.getCantidadTotal(), p.getCantidadDisponible(),
                p.getFechaVencimiento(), p.getEstado(), p.getImagenUrl(), null, p.getDistrito(),
                aproximar(p.getLatitud()), aproximar(p.getLongitud()), null, p.getFechaCreacion());
    }

    private BigDecimal aproximar(BigDecimal coordenada) {
        return coordenada == null ? null : coordenada.setScale(3, RoundingMode.HALF_UP);
    }

    private Publicacion buscar(UUID id) {
        return repository.findById(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("Publicación no encontrada."));
    }

    private void validarPropietario(Publicacion publicacion) {
        if (!publicacion.getDonante().getId().equals(SecurityUtils.usuarioIdActual())) {
            throw new ReglaNegocioException("Solo el donante propietario puede modificar esta publicación.");
        }
    }
    private void validarEditable(Publicacion publicacion) {
        if (publicacion.getEstado()
                == EstadoPublicacion.PARCIALMENTE_RESERVADA
                || publicacion.getEstado()
                == EstadoPublicacion.RESERVADA
                || publicacion.getEstado()
                == EstadoPublicacion.ENTREGADA
                || publicacion.getEstado()
                == EstadoPublicacion.CANCELADA
                || publicacion.getEstado()
                == EstadoPublicacion.VENCIDA
                || publicacion.getEstado()
                == EstadoPublicacion.BLOQUEADA) {

            throw new ReglaNegocioException(
                    "La publicación no puede editarse en su estado actual."
            );
        }
    }
    private String normalizar(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }
}
