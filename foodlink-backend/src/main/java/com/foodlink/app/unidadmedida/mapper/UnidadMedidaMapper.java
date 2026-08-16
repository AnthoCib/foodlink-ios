package com.foodlink.app.unidadmedida.mapper;

import com.foodlink.app.unidadmedida.dto.UnidadMedidaRequest;
import com.foodlink.app.unidadmedida.dto.UnidadMedidaResponse;
import com.foodlink.app.unidadmedida.domain.UnidadMedida;
import com.foodlink.app.shared.mapper.ConfiguracionMapper;
import org.mapstruct.BeanMapping;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;
import org.mapstruct.NullValuePropertyMappingStrategy;

@Mapper(config = ConfiguracionMapper.class)
public interface UnidadMedidaMapper {

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "version", ignore = true)
    @Mapping(target = "fechaCreacion", ignore = true)
    @Mapping(target = "fechaActualizacion", ignore = true)
    @Mapping(target = "activo", constant = "true")
    UnidadMedida toEntity(UnidadMedidaRequest request);

    UnidadMedidaResponse toResponse(UnidadMedida entity);

    @BeanMapping(nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
    @Mapping(target = "id", ignore = true)
    @Mapping(target = "version", ignore = true)
    @Mapping(target = "fechaCreacion", ignore = true)
    @Mapping(target = "fechaActualizacion", ignore = true)
    @Mapping(target = "activo", ignore = true)
    void update(UnidadMedidaRequest request, @MappingTarget UnidadMedida entity);
}
