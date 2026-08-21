import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public final class RepositorioAutenticacionRemoto: RepositorioAutenticacion {
    private let cliente: any ClienteHTTP

    public init(cliente: any ClienteHTTP) { self.cliente = cliente }

    public func iniciarSesion(identificador: String, contrasena: String) async throws -> SesionUsuario {
        let respuesta: RespuestaAPI<LoginResponseDTO> = try await cliente.ejecutar(
            SolicitudHTTP(
                ruta: RutasAPI.iniciarSesion,
                metodo: .post,
                cuerpo: try CodificadorJSON.codificar(
                    InicioSesionRequestDTO(identificador: identificador, contrasena: contrasena)
                ),
                requiereAutenticacion: false
            ),
            como: RespuestaAPI<LoginResponseDTO>.self
        )
        guard let dto = respuesta.datos else { throw ErrorAplicacion.respuestaInvalida }
        let rolesMoviles = dto.usuario.roles.filter { $0 == .receptor || $0 == .donante }
        guard let rol = rolesMoviles.sorted(by: { $0.rawValue < $1.rawValue }).first else {
            throw ErrorAplicacion.prohibido
        }
        return SesionUsuario(
            accessToken: dto.accessToken,
            refreshToken: dto.refreshToken,
            usuario: UsuarioResumen(
                id: dto.usuario.id,
                nombre: dto.usuario.nombres,
                correo: dto.usuario.correo,
                rol: rol
            )
        )
    }

    // El MVP remoto termina la sesión localmente; no depende del refresh token ni de la red.
    public func cerrarSesion() async throws {}
}

public final class RepositorioPublicacionesRemoto: RepositorioPublicaciones {
    private let cliente: any ClienteHTTP
    public init(cliente: any ClienteHTTP) { self.cliente = cliente }

    public func listarCategorias() async throws -> [CategoriaAlimento] {
        let respuesta: RespuestaAPI<Pagina<CategoriaResponseDTO>> = try await cliente.ejecutar(
            SolicitudHTTP(
                ruta: RutasAPI.categorias,
                metodo: .get,
                parametros: [URLQueryItem(name: "size", value: "100")],
                requiereAutenticacion: false
            ),
            como: RespuestaAPI<Pagina<CategoriaResponseDTO>>.self
        )
        return (respuesta.datos?.contenido ?? []).filter(\.activo).map {
            CategoriaAlimento(id: $0.id, codigo: $0.codigo, nombre: $0.nombre, icono: nil)
        }
    }

    public func listarUnidadesMedida() async throws -> [UnidadMedida] {
        let respuesta: RespuestaAPI<Pagina<UnidadMedidaResponseDTO>> = try await cliente.ejecutar(
            SolicitudHTTP(
                ruta: RutasAPI.unidadesMedida,
                metodo: .get,
                parametros: [URLQueryItem(name: "size", value: "100")],
                requiereAutenticacion: false
            ),
            como: RespuestaAPI<Pagina<UnidadMedidaResponseDTO>>.self
        )
        return (respuesta.datos?.contenido ?? []).filter(\.activo).map {
            UnidadMedida(id: $0.id, codigo: $0.codigo, nombre: $0.nombre, tipo: $0.tipo)
        }
    }

    public func buscar(filtro: FiltroPublicacion) async throws -> [PublicacionAlimento] {
        var parametros = [URLQueryItem(name: "page", value: "0"), URLQueryItem(name: "size", value: "100")]
        if !filtro.texto.isEmpty { parametros.append(URLQueryItem(name: "texto", value: filtro.texto)) }
        if let categoriaId = filtro.categoriaId { parametros.append(URLQueryItem(name: "categoriaId", value: categoriaId.uuidString)) }
        if let distrito = filtro.distrito { parametros.append(URLQueryItem(name: "distrito", value: distrito)) }
        let respuesta: RespuestaAPI<Pagina<PublicacionResponseDTO>> = try await cliente.ejecutar(
            SolicitudHTTP(ruta: RutasAPI.publicaciones, metodo: .get, parametros: parametros, requiereAutenticacion: false),
            como: RespuestaAPI<Pagina<PublicacionResponseDTO>>.self
        )
        let dtos = respuesta.datos?.contenido ?? []
#if DEBUG
        print("REMOTE DTO PUBLICACIONES: \(dtos.count)")
#endif
        let publicaciones = dtos.map(mapearPublicacion)
#if DEBUG
        print("REMOTE PUBLICACIONES MAPEADAS: \(publicaciones.count)")
#endif
        return publicaciones
    }

    public func buscarCercanas(coordenada: Coordenada, radioKm: Double) async throws -> [PublicacionAlimento] {
        let parametros = [
            URLQueryItem(name: "latitud", value: String(coordenada.latitud)),
            URLQueryItem(name: "longitud", value: String(coordenada.longitud)),
            URLQueryItem(name: "radioMetros", value: String(radioKm * 1000))
        ]
        let respuesta: RespuestaAPI<[PublicacionCercanaResponseDTO]> = try await cliente.ejecutar(
            SolicitudHTTP(ruta: RutasAPI.publicacionesCercanas, metodo: .get, parametros: parametros, requiereAutenticacion: false),
            como: RespuestaAPI<[PublicacionCercanaResponseDTO]>.self
        )
        return try (respuesta.datos ?? []).map { dto in
            PublicacionAlimento(
                id: dto.id,
                titulo: dto.titulo,
                descripcion: "Publicación disponible",
                categoria: CategoriaAlimento(id: UUID(), codigo: dto.categoria, nombre: dto.categoria),
                cantidadTotal: dto.cantidadDisponible,
                cantidadDisponible: dto.cantidadDisponible,
                unidad: dto.unidadMedida,
                fechaVencimiento: dto.fechaVencimiento,
                donanteId: UUID(),
                donanteNombre: "Donante FoodLink",
                donanteTipo: "DONANTE",
                distrito: dto.distrito,
                coordenada: try Coordenada(latitud: dto.latitud, longitud: dto.longitud),
                distanciaKilometros: dto.distanciaMetros / 1000,
                imagenesURL: dto.imagenUrl.map { [$0] } ?? [],
                estado: .disponible
            )
        }
    }

    public func obtenerDetalle(id: UUID) async throws -> PublicacionAlimento {
        let respuesta: RespuestaAPI<PublicacionResponseDTO> = try await cliente.ejecutar(
            SolicitudHTTP(ruta: RutasAPI.detallePublicacion(id.uuidString), metodo: .get, requiereAutenticacion: false),
            como: RespuestaAPI<PublicacionResponseDTO>.self
        )
        guard let dto = respuesta.datos else { throw ErrorAplicacion.noEncontrado("No se encontró la publicación.") }
        return mapearPublicacion(dto)
    }

    public func publicar(_ nueva: NuevaPublicacion) async throws -> PublicacionAlimento {
        guard let unidadMedidaId = nueva.unidadMedidaId else {
            throw ErrorAplicacion.validacion("Selecciona una unidad de medida válida.")
        }
        guard !nueva.titulo.isEmpty, !nueva.descripcion.isEmpty,
              nueva.cantidad > 0, nueva.fechaVencimiento > Date(),
              !nueva.direccion.isEmpty, !nueva.distrito.isEmpty else {
            throw ErrorAplicacion.validacion("Completa todos los campos obligatorios de la publicación.")
        }
        let dto = CrearPublicacionRequestDTO(
            categoriaId: nueva.categoriaId,
            unidadMedidaId: unidadMedidaId,
            titulo: nueva.titulo,
            descripcion: nueva.descripcion,
            cantidad: nueva.cantidad,
            fechaVencimiento: nueva.fechaVencimiento,
            imagenUrl: nil,
            direccionRecojo: nueva.direccion,
            distrito: nueva.distrito,
            latitud: nueva.coordenada.latitud,
            longitud: nueva.coordenada.longitud
        )
        let respuesta: RespuestaAPI<PublicacionResponseDTO> = try await cliente.ejecutar(
            SolicitudHTTP(ruta: RutasAPI.publicaciones, metodo: .post, cuerpo: try CodificadorJSON.codificar(dto)),
            como: RespuestaAPI<PublicacionResponseDTO>.self
        )
        guard let creada = respuesta.datos else { throw ErrorAplicacion.respuestaInvalida }
        return mapearPublicacion(creada)
    }

    public func obtenerInicioReceptor() async throws -> InicioReceptor {
        async let publicaciones = buscar(filtro: FiltroPublicacion())
        async let categorias = listarCategorias()
        return try await InicioReceptor(
            impacto: ResumenImpacto(donaciones: 0, kilogramos: 0, personasBeneficiadas: 0),
            publicacionesCercanas: publicaciones,
            categorias: categorias
        )
    }

    public func obtenerInicioDonante() async throws -> InicioDonante {
        InicioDonante(
            impacto: ResumenImpacto(donaciones: 0, kilogramos: 0, personasBeneficiadas: 0),
            donacionesRecientes: [],
            solicitudesPendientes: 0
        )
    }

    private func mapearPublicacion(_ dto: PublicacionResponseDTO) -> PublicacionAlimento {
        PublicacionAlimento(
            id: dto.id,
            titulo: dto.titulo,
            descripcion: dto.descripcion,
            categoria: CategoriaAlimento(id: dto.categoriaId, codigo: dto.categoria, nombre: dto.categoria),
            cantidadTotal: dto.cantidadTotal,
            cantidadDisponible: dto.cantidadDisponible,
            unidad: dto.unidadMedida,
            fechaVencimiento: dto.fechaVencimiento,
            fechaRecojo: nil,
            donanteId: dto.donanteId,
            donanteNombre: dto.donanteNombre,
            donanteTipo: "DONANTE",
            distrito: dto.distrito ?? "Sin distrito especificado",
            direccionReferencia: dto.direccionRecojo,
            coordenada: try? Coordenada(latitud: dto.latitud, longitud: dto.longitud),
            distanciaKilometros: nil,
            imagenesURL: dto.imagenUrl.map { [$0] } ?? [],
            estado: dto.estado,
            calificacion: nil,
            cantidadResenas: nil
        )
    }
}

public final class RepositorioSolicitudesRemoto: RepositorioSolicitudes {
    private let cliente: any ClienteHTTP
    public init(cliente: any ClienteHTTP) { self.cliente = cliente }

    public func crear(_ nueva: NuevaSolicitud) async throws -> SolicitudDonacion {
        let dto = CrearSolicitudRequestDTO(
            cantidadSolicitada: nueva.cantidad,
            beneficiariosEstimados: nueva.beneficiariosEstimados,
            fechaRecojoPropuesta: nueva.fechaRecojoPropuesta,
            mensaje: nueva.mensaje
        )
        let respuesta: RespuestaAPI<SolicitudResponseDTO> = try await cliente.ejecutar(
            SolicitudHTTP(ruta: RutasAPI.solicitarPublicacion(nueva.publicacionId.uuidString), metodo: .post, cuerpo: try CodificadorJSON.codificar(dto)),
            como: RespuestaAPI<SolicitudResponseDTO>.self
        )
        guard let solicitud = respuesta.datos else { throw ErrorAplicacion.respuestaInvalida }
        return mapear(solicitud)
    }

    public func listarMias(segmento: SegmentoSolicitudes) async throws -> [SolicitudDonacion] {
        let todas = try await obtenerPagina(ruta: RutasAPI.misSolicitudes)
        return todas.filter { solicitud in
            switch segmento {
            case .activas: solicitud.estado == .pendiente
            case .completadas: solicitud.estado == .aceptada
            case .canceladas: [.rechazada, .cancelada, .expirada].contains(solicitud.estado)
            }
        }
    }

    public func listarRecibidas(pendientes: Bool) async throws -> [SolicitudDonacion] {
        let todas = try await obtenerPagina(ruta: RutasAPI.solicitudesRecibidas)
        return todas.filter { pendientes ? $0.estado == .pendiente : $0.estado != .pendiente }
    }

    public func aceptar(id: UUID) async throws -> SolicitudDonacion {
        let _: RespuestaAPI<ReservaResponseDTO> = try await cliente.ejecutar(
            SolicitudHTTP(ruta: RutasAPI.aceptarSolicitud(id.uuidString), metodo: .patch),
            como: RespuestaAPI<ReservaResponseDTO>.self
        )
        guard let actualizada = try await obtenerPagina(ruta: RutasAPI.solicitudesRecibidas).first(where: { $0.id == id }) else {
            throw ErrorAplicacion.respuestaInvalida
        }
        return actualizada
    }

    public func rechazar(id: UUID, motivo: String?) async throws -> SolicitudDonacion {
        guard let motivo, !motivo.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw ErrorAplicacion.validacion("El motivo de rechazo es obligatorio.")
        }
        let respuesta: RespuestaAPI<SolicitudResponseDTO> = try await cliente.ejecutar(
            SolicitudHTTP(
                ruta: RutasAPI.rechazarSolicitud(id.uuidString),
                metodo: .patch,
                cuerpo: try CodificadorJSON.codificar(RechazarSolicitudRequestDTO(motivo: motivo))
            ),
            como: RespuestaAPI<SolicitudResponseDTO>.self
        )
        guard let solicitud = respuesta.datos else { throw ErrorAplicacion.respuestaInvalida }
        return mapear(solicitud)
    }

    public func cancelar(id: UUID) async throws -> SolicitudDonacion {
        let _: RespuestaAPIVacia = try await cliente.ejecutar(
            SolicitudHTTP(ruta: RutasAPI.cancelarSolicitud(id.uuidString), metodo: .patch),
            como: RespuestaAPIVacia.self
        )
        guard let actualizada = try await obtenerPagina(ruta: RutasAPI.misSolicitudes).first(where: { $0.id == id }) else {
            throw ErrorAplicacion.respuestaInvalida
        }
        return actualizada
    }

    private func obtenerPagina(ruta: String) async throws -> [SolicitudDonacion] {
        let respuesta: RespuestaAPI<Pagina<SolicitudResponseDTO>> = try await cliente.ejecutar(
            SolicitudHTTP(ruta: ruta, metodo: .get, parametros: [URLQueryItem(name: "size", value: "100")]),
            como: RespuestaAPI<Pagina<SolicitudResponseDTO>>.self
        )
        return (respuesta.datos?.contenido ?? []).map(mapear)
    }

    private func mapear(_ dto: SolicitudResponseDTO) -> SolicitudDonacion {
        SolicitudDonacion(
            id: dto.id,
            publicacionId: dto.publicacionId,
            publicacionTitulo: dto.publicacionTitulo,
            solicitanteId: dto.receptorId,
            solicitanteNombre: dto.receptorNombre,
            cantidadSolicitada: dto.cantidadSolicitada,
            unidad: "unidad",
            beneficiariosEstimados: dto.beneficiariosEstimados,
            mensaje: dto.mensaje,
            motivoRechazo: dto.motivoRespuesta,
            fechaRecojoPropuesta: dto.fechaRecojoPropuesta,
            estado: dto.estado,
            fechaCreacion: dto.fechaCreacion
        )
    }
}

private struct RespuestaAPIVacia: Decodable {}

// Fuera del alcance remoto del MVP. Se conservan adaptadores para no alterar la composición existente.
public final class RepositorioNotificacionesRemoto: RepositorioNotificaciones {
    public init(cliente: any ClienteHTTP) {}
    public func listar(filtro: FiltroNotificacion) async throws -> [Notificacion] { [] }
    public func marcarLeida(id: UUID) async throws {}
}

public final class RepositorioPerfilRemoto: RepositorioPerfil {
    public init(cliente: any ClienteHTTP) {}
    public func obtenerPerfil() async throws -> PerfilUsuario { throw ErrorAplicacion.respuestaInvalida }
    public func actualizarPerfil(_ perfil: PerfilUsuario) async throws -> PerfilUsuario { perfil }
}
