package com.foodlink.app.config;

import com.foodlink.app.categoria.domain.Categoria;
import com.foodlink.app.unidadmedida.domain.UnidadMedida;
import com.foodlink.app.categoria.repository.CategoriaRepository;
import com.foodlink.app.unidadmedida.repository.UnidadMedidaRepository;
import com.foodlink.app.usuario.domain.EstadoUsuario;
import com.foodlink.app.usuario.domain.Rol;
import com.foodlink.app.usuario.domain.RolCodigo;
import com.foodlink.app.usuario.domain.Usuario;
import com.foodlink.app.usuario.repository.RolRepository;
import com.foodlink.app.usuario.repository.UsuarioRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashSet;
import java.util.Locale;
import java.util.Set;

@Component
@RequiredArgsConstructor
public class DataInitializer implements ApplicationRunner {

    private final RolRepository rolRepository;
    private final UsuarioRepository usuarioRepository;
    private final CategoriaRepository categoriaRepository;
    private final UnidadMedidaRepository unidadRepository;
    private final PasswordEncoder passwordEncoder;

    @Value("${app.admin.username}") private String adminUsername;
    @Value("${app.admin.email}") private String adminEmail;
    @Value("${app.admin.password}") private String adminPassword;
    @Value("${app.admin.nombres}") private String adminNombres;

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        crearRoles();
        crearCatalogos();
        crearAdmin();
    }

    private void crearRoles() {
        crearRol(RolCodigo.ADMINISTRADOR, "Administrador");
        crearRol(RolCodigo.DONANTE, "Donante");
        crearRol(RolCodigo.RECEPTOR, "Receptor");
    }

    private void crearRol(RolCodigo codigo, String nombre) {
        if (rolRepository.findByCodigo(codigo).isEmpty()) {
            rolRepository.save(new Rol(codigo, nombre));
        }
    }

    private void crearCatalogos() {
        crearCategoria("PANADERIA", "Panadería");
        crearCategoria("COMIDAS", "Comidas preparadas");
        crearCategoria("FRUTAS", "Frutas");
        crearCategoria("BEBIDAS", "Bebidas");
        crearCategoria("OTROS", "Otros");

        crearUnidad("KG", "Kilogramo", "PESO");
        crearUnidad("UNIDAD", "Unidad", "CANTIDAD");
        crearUnidad("PORCION", "Porción", "CANTIDAD");
        crearUnidad("CAJA", "Caja", "CANTIDAD");
    }

    private void crearCategoria(String codigo, String nombre) {
        if (!categoriaRepository.existsByCodigoIgnoreCase(codigo)) {
            Categoria categoria = new Categoria();
            categoria.setCodigo(codigo);
            categoria.setNombre(nombre);
            categoria.setActivo(true);
            categoriaRepository.save(categoria);
        }
    }

    private void crearUnidad(String codigo, String nombre, String tipo) {
        if (!unidadRepository.existsByCodigoIgnoreCase(codigo)) {
            UnidadMedida unidad = new UnidadMedida();
            unidad.setCodigo(codigo);
            unidad.setNombre(nombre);
            unidad.setTipo(tipo);
            unidad.setActivo(true);
            unidadRepository.save(unidad);
        }
    }

    private void crearAdmin() {
        String username = adminUsername.trim().toLowerCase(Locale.ROOT);
        String correo = adminEmail.trim().toLowerCase(Locale.ROOT);
        if (usuarioRepository.existsByUsernameIgnoreCase(username) || usuarioRepository.existsByCorreoIgnoreCase(correo)) {
            return;
        }
        Rol rolAdmin = rolRepository.findByCodigo(RolCodigo.ADMINISTRADOR).orElseThrow();
        Usuario admin = new Usuario();
        admin.setUsername(username);
        admin.setCorreo(correo);
        admin.setContrasenaHash(passwordEncoder.encode(adminPassword));
        admin.setNombres(adminNombres);
        admin.setEstado(EstadoUsuario.ACTIVO);
        admin.setRoles(new HashSet<>(Set.of(rolAdmin)));
        usuarioRepository.save(admin);
    }
}
