package com.foodlink.app.unidadmedida.service;

import com.foodlink.app.unidadmedida.dto.UnidadMedidaRequest;
import com.foodlink.app.unidadmedida.dto.UnidadMedidaResponse;
import com.foodlink.app.unidadmedida.mapper.UnidadMedidaMapper;
import com.foodlink.app.unidadmedida.domain.UnidadMedida;
import com.foodlink.app.unidadmedida.repository.UnidadMedidaRepository;
import com.foodlink.app.shared.exception.ConflictoException;
import com.foodlink.app.shared.exception.RecursoNoEncontradoException;
import com.foodlink.app.shared.service.ICRUD;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

@Service
@RequiredArgsConstructor
public class UnidadMedidaService implements ICRUD<UnidadMedidaRequest, UnidadMedidaRequest, UnidadMedidaResponse, UUID> {

    private final UnidadMedidaRepository repository;
    private final UnidadMedidaMapper mapper;

    @Override
    @Transactional
    public UnidadMedidaResponse crear(UnidadMedidaRequest request) {
        if (repository.existsByCodigoIgnoreCase(request.codigo())) {
            throw new ConflictoException("Ya existe una unidad con ese código.");
        }
        return mapper.toResponse(repository.save(mapper.toEntity(request)));
    }

    @Override
    @Transactional
    public UnidadMedidaResponse actualizar(UUID id, UnidadMedidaRequest request) {
        UnidadMedida entity = buscar(id);
        mapper.update(request, entity);
        return mapper.toResponse(repository.save(entity));
    }

    @Override
    @Transactional(readOnly = true)
    public UnidadMedidaResponse obtenerPorId(UUID id) {
        return mapper.toResponse(buscar(id));
    }

    @Override
    @Transactional(readOnly = true)
    public Page<UnidadMedidaResponse> listar(Pageable pageable) {
        return repository.findAll(pageable).map(mapper::toResponse);
    }

    @Override
    @Transactional
    public void eliminar(UUID id) {
        UnidadMedida entity = buscar(id);
        entity.setActivo(false);
        repository.save(entity);
    }

    private UnidadMedida buscar(UUID id) {
        return repository.findById(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("Unidad de medida no encontrada."));
    }
}
