package com.foodlink.app.shared.service;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

public interface ICRUD<C, U, R, ID> {
    R crear(C request);
    R actualizar(ID id, U request);
    R obtenerPorId(ID id);
    Page<R> listar(Pageable pageable);
    void eliminar(ID id);
}
