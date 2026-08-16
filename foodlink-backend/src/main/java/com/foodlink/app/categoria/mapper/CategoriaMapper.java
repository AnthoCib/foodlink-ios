package com.foodlink.app.categoria.mapper;

import com.foodlink.app.categoria.dto.CategoriaRequest;
import com.foodlink.app.categoria.dto.CategoriaResponse;
import com.foodlink.app.categoria.domain.Categoria;
import com.foodlink.app.shared.mapper.ConfiguracionMapper;
import org.mapstruct.BeanMapping;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;
import org.mapstruct.NullValuePropertyMappingStrategy;

@Mapper(config = ConfiguracionMapper.class)
public interface CategoriaMapper {

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "version", ignore = true)
    @Mapping(target = "fechaCreacion", ignore = true)
    @Mapping(target = "fechaActualizacion", ignore = true)
    @Mapping(target = "activo", constant = "true")
    Categoria toEntity(CategoriaRequest request);

    CategoriaResponse toResponse(Categoria entity);

    @BeanMapping(nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
    @Mapping(target = "id", ignore = true)
    @Mapping(target = "version", ignore = true)
    @Mapping(target = "fechaCreacion", ignore = true)
    @Mapping(target = "fechaActualizacion", ignore = true)
    @Mapping(target = "activo", ignore = true)
    void update(CategoriaRequest request, @MappingTarget Categoria entity);
}
