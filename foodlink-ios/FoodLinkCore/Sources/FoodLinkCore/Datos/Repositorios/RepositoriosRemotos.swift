import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public final class RepositorioAutenticacionRemoto: RepositorioAutenticacion {
    private let cliente: any ClienteHTTP

    public init(cliente: any ClienteHTTP) { self.cliente = cliente }

    public func iniciarSesion(identificador: String, contrasena: String) async throws -> SesionUsuario {
        let cuerpo = try CodificadorJSON.codificar(
            InicioSesionRequestDTO(identificador: identificador, contrasena: contrasena)
        )
        let respuesta: RespuestaAPI<SesionUsuario> = try await cliente.ejecutar(
            SolicitudHTTP(
                ruta: RutasAPI.iniciarSesion,
                metodo: .post,
                cuerpo: cuerpo,
                requiereAutenticacion: false
            ),
            como: RespuestaAPI<SesionUsuario>.self
        )
        guard let sesion = respuesta.datos else {
            throw ErrorAplicacion.servidor(codigo: 200, mensaje: respuesta.mensaje)
        }
        return sesion
    }

    public func cerrarSesion() async throws {
        let _: RespuestaAPI<Bool> = try await cliente.ejecutar(
            SolicitudHTTP(ruta: RutasAPI.cerrarSesion, metodo: .post),
            como: RespuestaAPI<Bool>.self
        )
    }
}

public final class RepositorioPublicacionesRemoto: RepositorioPublicaciones {
    private let cliente: any ClienteHTTP
    public init(cliente: any ClienteHTTP) { self.cliente = cliente }

    public func listarCategorias() async throws -> [CategoriaAlimento] {
        let respuesta: RespuestaAPI<[CategoriaAlimento]> = try await cliente.ejecutar(
            SolicitudHTTP(ruta: RutasAPI.categorias, metodo: .get),
            como: RespuestaAPI<[CategoriaAlimento]>.self
        )
        return respuesta.datos ?? []
    }

    public func buscar(filtro: FiltroPublicacion) async throws -> [PublicacionAlimento] {
        var parametros = [URLQueryItem(name: "distanciaKm", value: String(filtro.distanciaMaximaKm))]
        if !filtro.texto.isEmpty { parametros.append(URLQueryItem(name: "texto", value: filtro.texto)) }
        if let categoriaId = filtro.categoriaId { parametros.append(URLQueryItem(name: "categoriaId", value: categoriaId.uuidString)) }
        if let disponibilidad = filtro.disponibilidad { parametros.append(URLQueryItem(name: "disponibilidad", value: disponibilidad)) }
        if let tipoDonante = filtro.tipoDonante { parametros.append(URLQueryItem(name: "tipoDonante", value: tipoDonante)) }
        if let distrito = filtro.distrito { parametros.append(URLQueryItem(name: "distrito", value: distrito)) }

        let respuesta: RespuestaAPI<[PublicacionAlimento]> = try await cliente.ejecutar(
            SolicitudHTTP(ruta: RutasAPI.publicaciones, metodo: .get, parametros: parametros),
            como: RespuestaAPI<[PublicacionAlimento]>.self
        )
        return respuesta.datos ?? []
    }

    public func buscarCercanas(coordenada: Coordenada, radioKm: Double) async throws -> [PublicacionAlimento] {
        let parametros = [
            URLQueryItem(name: "latitud", value: String(coordenada.latitud)),
            URLQueryItem(name: "longitud", value: String(coordenada.longitud)),
            URLQueryItem(name: "radioMetros", value: String(radioKm * 1000))
        ]
        let respuesta: RespuestaAPI<[PublicacionAlimento]> = try await cliente.ejecutar(
            SolicitudHTTP(ruta: RutasAPI.publicacionesCercanas, metodo: .get, parametros: parametros),
            como: RespuestaAPI<[PublicacionAlimento]>.self
        )
        return respuesta.datos ?? []
    }

    public func obtenerDetalle(id: UUID) async throws -> PublicacionAlimento {
        let respuesta: RespuestaAPI<PublicacionAlimento> = try await cliente.ejecutar(
            SolicitudHTTP(ruta: RutasAPI.detallePublicacion(id.uuidString), metodo: .get),
            como: RespuestaAPI<PublicacionAlimento>.self
        )
        guard let publicacion = respuesta.datos else {
            throw ErrorAplicacion.noEncontrado("No se encontró la publicación.")
        }
        return publicacion
    }

    public func publicar(_ nuevaPublicacion: NuevaPublicacion) async throws -> PublicacionAlimento {
        let dto = CrearPublicacionRequestDTO(
            titulo: nuevaPublicacion.titulo,
            descripcion: nuevaPublicacion.descripcion,
            categoriaId: nuevaPublicacion.categoriaId,
            cantidad: nuevaPublicacion.cantidad,
            unidad: nuevaPublicacion.unidad,
            fechaVencimiento: nuevaPublicacion.fechaVencimiento,
            fechaRecojo: nuevaPublicacion.fechaRecojo,
            direccion: nuevaPublicacion.direccion,
            latitud: nuevaPublicacion.coordenada.latitud,
            longitud: nuevaPublicacion.coordenada.longitud
        )
        let respuesta: RespuestaAPI<PublicacionAlimento> = try await cliente.ejecutar(
            SolicitudHTTP(ruta: RutasAPI.publicaciones, metodo: .post, cuerpo: try CodificadorJSON.codificar(dto)),
            como: RespuestaAPI<PublicacionAlimento>.self
        )
        guard let publicacion = respuesta.datos else {
            throw ErrorAplicacion.servidor(codigo: 200, mensaje: respuesta.mensaje)
        }
        return publicacion
    }

    public func obtenerInicioReceptor() async throws -> InicioReceptor {
        let respuesta: RespuestaAPI<InicioReceptor> = try await cliente.ejecutar(
            SolicitudHTTP(ruta: RutasAPI.inicioReceptor, metodo: .get),
            como: RespuestaAPI<InicioReceptor>.self
        )
        guard let datos = respuesta.datos else { throw ErrorAplicacion.respuestaInvalida }
        return datos
    }

    public func obtenerInicioDonante() async throws -> InicioDonante {
        let respuesta: RespuestaAPI<InicioDonante> = try await cliente.ejecutar(
            SolicitudHTTP(ruta: RutasAPI.inicioDonante, metodo: .get),
            como: RespuestaAPI<InicioDonante>.self
        )
        guard let datos = respuesta.datos else { throw ErrorAplicacion.respuestaInvalida }
        return datos
    }
}

public final class RepositorioSolicitudesRemoto: RepositorioSolicitudes {
    private let cliente: any ClienteHTTP
    public init(cliente: any ClienteHTTP) { self.cliente = cliente }

    public func crear(_ nuevaSolicitud: NuevaSolicitud) async throws -> SolicitudDonacion {
        let dto = CrearSolicitudRequestDTO(
            cantidad: nuevaSolicitud.cantidad,
            beneficiariosEstimados: nuevaSolicitud.beneficiariosEstimados,
            fechaRecojoPropuesta: nuevaSolicitud.fechaRecojoPropuesta,
            mensaje: nuevaSolicitud.mensaje
        )
        let respuesta: RespuestaAPI<SolicitudDonacion> = try await cliente.ejecutar(
            SolicitudHTTP(
                ruta: RutasAPI.solicitarPublicacion(nuevaSolicitud.publicacionId.uuidString),
                metodo: .post,
                cuerpo: try CodificadorJSON.codificar(dto)
            ),
            como: RespuestaAPI<SolicitudDonacion>.self
        )
        guard let solicitud = respuesta.datos else { throw ErrorAplicacion.respuestaInvalida }
        return solicitud
    }

    public func listarMias(segmento: SegmentoSolicitudes) async throws -> [SolicitudDonacion] {
        let respuesta: RespuestaAPI<[SolicitudDonacion]> = try await cliente.ejecutar(
            SolicitudHTTP(
                ruta: RutasAPI.misSolicitudes,
                metodo: .get,
                parametros: [URLQueryItem(name: "segmento", value: segmento.rawValue)]
            ),
            como: RespuestaAPI<[SolicitudDonacion]>.self
        )
        return respuesta.datos ?? []
    }

    public func listarRecibidas(pendientes: Bool) async throws -> [SolicitudDonacion] {
        let respuesta: RespuestaAPI<[SolicitudDonacion]> = try await cliente.ejecutar(
            SolicitudHTTP(
                ruta: RutasAPI.solicitudesRecibidas,
                metodo: .get,
                parametros: [URLQueryItem(name: "pendientes", value: String(pendientes))]
            ),
            como: RespuestaAPI<[SolicitudDonacion]>.self
        )
        return respuesta.datos ?? []
    }

    public func aceptar(id: UUID) async throws -> SolicitudDonacion {
        let respuesta: RespuestaAPI<SolicitudDonacion> = try await cliente.ejecutar(
            SolicitudHTTP(ruta: RutasAPI.aceptarSolicitud(id.uuidString), metodo: .post),
            como: RespuestaAPI<SolicitudDonacion>.self
        )
        guard let solicitud = respuesta.datos else { throw ErrorAplicacion.respuestaInvalida }
        return solicitud
    }

    public func cancelar(id: UUID) async throws -> SolicitudDonacion {
        throw ErrorAplicacion.conflicto(
            "La cancelación no está disponible en este modo."
        )
    }

    public func rechazar(id: UUID, motivo: String?) async throws -> SolicitudDonacion {
        let respuesta: RespuestaAPI<SolicitudDonacion> = try await cliente.ejecutar(
            SolicitudHTTP(
                ruta: RutasAPI.rechazarSolicitud(id.uuidString),
                metodo: .post,
                cuerpo: try CodificadorJSON.codificar(RechazarSolicitudRequestDTO(motivo: motivo))
            ),
            como: RespuestaAPI<SolicitudDonacion>.self
        )
        guard let solicitud = respuesta.datos else { throw ErrorAplicacion.respuestaInvalida }
        return solicitud
    }
}

public final class RepositorioNotificacionesRemoto: RepositorioNotificaciones {
    private let cliente: any ClienteHTTP
    public init(cliente: any ClienteHTTP) { self.cliente = cliente }

    public func listar(filtro: FiltroNotificacion) async throws -> [Notificacion] {
        let respuesta: RespuestaAPI<[Notificacion]> = try await cliente.ejecutar(
            SolicitudHTTP(
                ruta: RutasAPI.notificaciones,
                metodo: .get,
                parametros: [URLQueryItem(name: "filtro", value: filtro.rawValue)]
            ),
            como: RespuestaAPI<[Notificacion]>.self
        )
        return respuesta.datos ?? []
    }

    public func marcarLeida(id: UUID) async throws {
        let _: RespuestaAPI<Bool> = try await cliente.ejecutar(
            SolicitudHTTP(ruta: RutasAPI.leerNotificacion(id.uuidString), metodo: .patch),
            como: RespuestaAPI<Bool>.self
        )
    }
}

public final class RepositorioPerfilRemoto: RepositorioPerfil {
    private let cliente: any ClienteHTTP
    public init(cliente: any ClienteHTTP) { self.cliente = cliente }

    public func obtenerPerfil() async throws -> PerfilUsuario {
        let respuesta: RespuestaAPI<PerfilUsuario> = try await cliente.ejecutar(
            SolicitudHTTP(ruta: RutasAPI.perfil, metodo: .get),
            como: RespuestaAPI<PerfilUsuario>.self
        )
        guard let perfil = respuesta.datos else { throw ErrorAplicacion.respuestaInvalida }
        return perfil
    }

    public func actualizarPerfil(_ perfil: PerfilUsuario) async throws -> PerfilUsuario {
        let dto = ActualizarPerfilRequestDTO(
            nombreCompleto: perfil.nombreCompleto,
            correo: perfil.correo,
            telefono: perfil.telefono,
            direccion: perfil.direccion,
            distrito: perfil.distrito,
            organizacion: perfil.organizacion
        )
        let respuesta: RespuestaAPI<PerfilUsuario> = try await cliente.ejecutar(
            SolicitudHTTP(ruta: RutasAPI.perfil, metodo: .put, cuerpo: try CodificadorJSON.codificar(dto)),
            como: RespuestaAPI<PerfilUsuario>.self
        )
        guard let actualizado = respuesta.datos else { throw ErrorAplicacion.respuestaInvalida }
        return actualizado
    }
}
