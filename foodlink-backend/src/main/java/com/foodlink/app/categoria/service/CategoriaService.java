package com.foodlink.app.categoria.service;

import com.foodlink.app.categoria.dto.CategoriaRequest;
import com.foodlink.app.categoria.dto.CategoriaResponse;
import com.foodlink.app.categoria.mapper.CategoriaMapper;
import com.foodlink.app.categoria.domain.Categoria;
import com.foodlink.app.categoria.repository.CategoriaRepository;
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
public class CategoriaService implements ICRUD<CategoriaRequest, CategoriaRequest, CategoriaResponse, UUID> {

    private final CategoriaRepository repository;
    private final CategoriaMapper mapper;

    @Override
    @Transactional
    public CategoriaResponse crear(CategoriaRequest request) {
        if (repository.existsByCodigoIgnoreCase(request.codigo())) {
            throw new ConflictoException("Ya existe una categoría con ese código.");
        }
        return mapper.toResponse(repository.save(mapper.toEntity(request)));
    }

    @Override
    @Transactional
    public CategoriaResponse actualizar(UUID id, CategoriaRequest request) {
        Categoria entity = buscar(id);
        mapper.update(request, entity);
        return mapper.toResponse(repository.save(entity));
    }

    @Override
    @Transactional(readOnly = true)
    public CategoriaResponse obtenerPorId(UUID id) {
        return mapper.toResponse(buscar(id));
    }

    @Override
    @Transactional(readOnly = true)
    public Page<CategoriaResponse> listar(Pageable pageable) {
        return repository.findAll(pageable).map(mapper::toResponse);
    }

    @Override
    @Transactional
    public void eliminar(UUID id) {
        Categoria entity = buscar(id);
        entity.setActivo(false);
        repository.save(entity);
    }

    private Categoria buscar(UUID id) {
        return repository.findById(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("Categoría no encontrada."));
    }
}
