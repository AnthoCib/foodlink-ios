import Foundation

public enum DatosMock {
    public static let categoriaPanaderia = CategoriaAlimento(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000001")!,
        codigo: "PANADERIA",
        nombre: "Panadería",
        icono: "baguette"
    )
    public static let categoriaComidas = CategoriaAlimento(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000002")!,
        codigo: "COMIDAS",
        nombre: "Comidas",
        icono: "fork.knife"
    )
    public static let categoriaFrutas = CategoriaAlimento(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000003")!,
        codigo: "FRUTAS",
        nombre: "Frutas",
        icono: "apple.logo"
    )
    public static let categoriaVerduras = CategoriaAlimento(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000004")!,
        codigo: "VERDURAS",
        nombre: "Verduras",
        icono: "leaf.fill"
    )
    public static let categoriaLacteos = CategoriaAlimento(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000005")!,
        codigo: "LACTEOS",
        nombre: "Lácteos",
        icono: "shippingbox.fill"
    )
    public static let categoriaBebidas = CategoriaAlimento(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000006")!,
        codigo: "BEBIDAS",
        nombre: "Bebidas",
        icono: "drop.fill"
    )
    public static let categoriaCereales = CategoriaAlimento(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000007")!,
        codigo: "CEREALES",
        nombre: "Cereales",
        icono: "takeoutbag.and.cup.and.straw.fill"
    )
    public static let categoriaConservas = CategoriaAlimento(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000008")!,
        codigo: "CONSERVAS",
        nombre: "Conservas",
        icono: "archivebox.fill"
    )
    public static let categoriaPostres = CategoriaAlimento(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000009")!,
        codigo: "POSTRES",
        nombre: "Postres",
        icono: "gift.fill"
    )
    public static let categoriaOtros = CategoriaAlimento(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000010")!,
        codigo: "OTROS",
        nombre: "Otros",
        icono: "square.grid.2x2.fill"
    )

    public static var categorias: [CategoriaAlimento] {
        [
            categoriaPanaderia,
            categoriaComidas,
            categoriaFrutas,
            categoriaVerduras,
            categoriaLacteos,
            categoriaBebidas,
            categoriaCereales,
            categoriaConservas,
            categoriaPostres,
            categoriaOtros
        ]
    }

    public static let unidades = [
        "unidades",
        "kg",
        "gramos",
        "litros",
        "porciones",
        "cajas",
        "paquetes"
    ]

    public static var publicaciones: [PublicacionAlimento] {
        let ahora = Date()
        let coordenada1 = try? Coordenada(latitud: -11.8775, longitud: -77.0711)
        let coordenada2 = try? Coordenada(latitud: -11.8720, longitud: -77.0660)
        let coordenada3 = try? Coordenada(latitud: -11.8810, longitud: -77.0750)
        let coordenada4 = try? Coordenada(latitud: -11.8890, longitud: -77.0810)
        let coordenada5 = try? Coordenada(latitud: -12.0040, longitud: -77.1120)
        let coordenada6 = try? Coordenada(latitud: -11.8520, longitud: -77.1420)
        return [
            PublicacionAlimento(
                id: UUID(uuidString: "20000000-0000-0000-0000-000000000001")!,
                titulo: "Pan francés del día",
                descripcion: "Pan recién horneado y conservado en buenas condiciones.",
                categoria: categoriaPanaderia,
                cantidadTotal: 30,
                cantidadDisponible: 30,
                unidad: "unidades",
                fechaVencimiento: ahora.addingTimeInterval(60 * 60 * 12),
                fechaRecojo: ahora.addingTimeInterval(60 * 60 * 3),
                donanteId: usuarioDonante.id,
                donanteNombre: "Panadería San José",
                donanteTipo: "Empresa",
                distrito: "Ventanilla",
                direccionReferencia: "A dos cuadras de la plaza principal",
                coordenada: coordenada1,
                distanciaKilometros: 0.3,
                imagenesURL: [URL(string: "foodlink-asset://publicacion-pan")!],
                estado: .disponible,
                calificacion: 4.8,
                cantidadResenas: 128
            ),
            PublicacionAlimento(
                id: UUID(uuidString: "20000000-0000-0000-0000-000000000002")!,
                titulo: "Menús preparados",
                descripcion: "Porciones listas para recoger durante la tarde.",
                categoria: categoriaComidas,
                cantidadTotal: 10,
                cantidadDisponible: 10,
                unidad: "porciones",
                fechaVencimiento: ahora.addingTimeInterval(60 * 60 * 8),
                fechaRecojo: ahora.addingTimeInterval(60 * 60 * 2),
                donanteId: usuarioDonante.id,
                donanteNombre: "Restaurante Buena Sazón",
                donanteTipo: "Empresa",
                distrito: "Ventanilla",
                coordenada: coordenada2,
                distanciaKilometros: 0.6,
                imagenesURL: [URL(string: "foodlink-asset://publicacion-comidas")!],
                estado: .disponible
            ),
            PublicacionAlimento(
                id: UUID(uuidString: "20000000-0000-0000-0000-000000000003")!,
                titulo: "Frutas variadas",
                descripcion: "Frutas aptas para consumo y entrega inmediata.",
                categoria: categoriaFrutas,
                cantidadTotal: 5,
                cantidadDisponible: 5,
                unidad: "kg",
                fechaVencimiento: ahora.addingTimeInterval(60 * 60 * 24),
                fechaRecojo: ahora.addingTimeInterval(60 * 60 * 4),
                donanteId: usuarioDonante.id,
                donanteNombre: "Mercado Solidario",
                donanteTipo: "Organización",
                distrito: "Ventanilla",
                coordenada: coordenada3,
                distanciaKilometros: 1.2,
                imagenesURL: [URL(string: "foodlink-asset://publicacion-frutas")!],
                estado: .disponible
            ),
            PublicacionAlimento(
                id: UUID(uuidString: "20000000-0000-0000-0000-000000000004")!,
                titulo: "Canasta de verduras frescas",
                descripcion: "Verduras variadas seleccionadas y listas para recoger.",
                categoria: categoriaVerduras,
                cantidadTotal: 8,
                cantidadDisponible: 8,
                unidad: "kg",
                fechaVencimiento: ahora.addingTimeInterval(60 * 60 * 36),
                fechaRecojo: ahora.addingTimeInterval(60 * 60 * 5),
                donanteId: usuarioDonante.id,
                donanteNombre: "Biohuerto Comunitario",
                donanteTipo: "Organización",
                distrito: "Ventanilla",
                direccionReferencia: "Cerca del parque central",
                coordenada: coordenada4,
                distanciaKilometros: 1.5,
                imagenesURL: [URL(string: "foodlink-placeholder://verduras")!],
                estado: .disponible
            ),
            PublicacionAlimento(
                id: UUID(uuidString: "20000000-0000-0000-0000-000000000005")!,
                titulo: "Yogures próximos a vencer",
                descripcion: "Yogures refrigerados en envases individuales sellados.",
                categoria: categoriaLacteos,
                cantidadTotal: 24,
                cantidadDisponible: 24,
                unidad: "unidades",
                fechaVencimiento: ahora.addingTimeInterval(60 * 60 * 48),
                fechaRecojo: ahora.addingTimeInterval(60 * 60 * 4),
                donanteId: usuarioDonante.id,
                donanteNombre: "Tienda Vecinal Norte",
                donanteTipo: "Empresa",
                distrito: "Puente Piedra",
                direccionReferencia: "Frente al mercado Huamantanga",
                coordenada: coordenada5,
                distanciaKilometros: 4.8,
                imagenesURL: [URL(string: "foodlink-placeholder://lacteos")!],
                estado: .disponible
            ),
            PublicacionAlimento(
                id: UUID(uuidString: "20000000-0000-0000-0000-000000000006")!,
                titulo: "Agua embotellada",
                descripcion: "Botellas de agua sin abrir almacenadas correctamente.",
                categoria: categoriaBebidas,
                cantidadTotal: 18,
                cantidadDisponible: 18,
                unidad: "unidades",
                fechaVencimiento: ahora.addingTimeInterval(60 * 60 * 24 * 90),
                fechaRecojo: ahora.addingTimeInterval(60 * 60 * 6),
                donanteId: usuarioDonante.id,
                donanteNombre: "Centro Logístico Callao",
                donanteTipo: "Empresa",
                distrito: "Callao",
                direccionReferencia: "Ingreso por la puerta principal",
                coordenada: coordenada6,
                distanciaKilometros: 6.2,
                imagenesURL: [URL(string: "foodlink-placeholder://bebidas")!],
                estado: .disponible
            ),
            PublicacionAlimento(
                id: UUID(uuidString: "20000000-0000-0000-0000-000000000007")!,
                titulo: "Arroz en bolsas",
                descripcion: "Bolsas selladas de arroz listas para distribución comunitaria.",
                categoria: categoriaCereales,
                cantidadTotal: 15,
                cantidadDisponible: 15,
                unidad: "kg",
                fechaVencimiento: ahora.addingTimeInterval(60 * 60 * 24 * 120),
                fechaRecojo: ahora.addingTimeInterval(60 * 60 * 8),
                donanteId: usuarioDonante.id,
                donanteNombre: "Almacén Solidario",
                donanteTipo: "Organización",
                distrito: "Ventanilla",
                coordenada: coordenada1,
                distanciaKilometros: 0.9,
                imagenesURL: [URL(string: "foodlink-placeholder://cereales")!],
                estado: .disponible
            ),
            PublicacionAlimento(
                id: UUID(uuidString: "20000000-0000-0000-0000-000000000008")!,
                titulo: "Leche en cajas",
                descripcion: "Cajas de leche UHT cerradas y dentro de su fecha de consumo.",
                categoria: categoriaLacteos,
                cantidadTotal: 12,
                cantidadDisponible: 12,
                unidad: "litros",
                fechaVencimiento: ahora.addingTimeInterval(60 * 60 * 24 * 30),
                fechaRecojo: ahora.addingTimeInterval(60 * 60 * 7),
                donanteId: usuarioDonante.id,
                donanteNombre: "Distribuidora Bahía",
                donanteTipo: "Empresa",
                distrito: "Callao",
                coordenada: coordenada6,
                distanciaKilometros: 5.7,
                imagenesURL: [URL(string: "foodlink-placeholder://lacteos")!],
                estado: .disponible
            ),
            PublicacionAlimento(
                id: UUID(uuidString: "20000000-0000-0000-0000-000000000009")!,
                titulo: "Conservas de atún",
                descripcion: "Latas selladas de atún con etiquetado y fecha vigente.",
                categoria: categoriaConservas,
                cantidadTotal: 20,
                cantidadDisponible: 20,
                unidad: "unidades",
                fechaVencimiento: ahora.addingTimeInterval(60 * 60 * 24 * 180),
                fechaRecojo: ahora.addingTimeInterval(60 * 60 * 9),
                donanteId: usuarioDonante.id,
                donanteNombre: "Despensa Puerto Nuevo",
                donanteTipo: "Empresa",
                distrito: "Callao",
                coordenada: coordenada2,
                distanciaKilometros: 6.8,
                imagenesURL: [URL(string: "foodlink-placeholder://conservas")!],
                estado: .disponible
            ),
            PublicacionAlimento(
                id: UUID(uuidString: "20000000-0000-0000-0000-000000000010")!,
                titulo: "Avena empaquetada",
                descripcion: "Paquetes de avena sellados para desayunos nutritivos.",
                categoria: categoriaCereales,
                cantidadTotal: 10,
                cantidadDisponible: 10,
                unidad: "paquetes",
                fechaVencimiento: ahora.addingTimeInterval(60 * 60 * 24 * 75),
                fechaRecojo: ahora.addingTimeInterval(60 * 60 * 10),
                donanteId: usuarioDonante.id,
                donanteNombre: "Cooperativa Buen Día",
                donanteTipo: "Organización",
                distrito: "Ancón",
                coordenada: coordenada3,
                distanciaKilometros: 8.5,
                imagenesURL: [URL(string: "foodlink-placeholder://cereales")!],
                estado: .disponible
            ),
            PublicacionAlimento(
                id: UUID(uuidString: "20000000-0000-0000-0000-000000000011")!,
                titulo: "Galletas y postres",
                descripcion: "Paquetes surtidos cerrados, ideales para compartir en comunidad.",
                categoria: categoriaPostres,
                cantidadTotal: 16,
                cantidadDisponible: 16,
                unidad: "paquetes",
                fechaVencimiento: ahora.addingTimeInterval(60 * 60 * 24 * 20),
                fechaRecojo: ahora.addingTimeInterval(60 * 60 * 5),
                donanteId: usuarioDonante.id,
                donanteNombre: "Cafetería Encuentro",
                donanteTipo: "Empresa",
                distrito: "Puente Piedra",
                coordenada: coordenada5,
                distanciaKilometros: 4.4,
                imagenesURL: [URL(string: "foodlink-placeholder://postres")!],
                estado: .disponible
            ),
            PublicacionAlimento(
                id: UUID(uuidString: "20000000-0000-0000-0000-000000000012")!,
                titulo: "Papa y camote",
                descripcion: "Tubérculos frescos, limpios y aptos para preparación inmediata.",
                categoria: categoriaVerduras,
                cantidadTotal: 12,
                cantidadDisponible: 12,
                unidad: "kg",
                fechaVencimiento: ahora.addingTimeInterval(60 * 60 * 72),
                fechaRecojo: ahora.addingTimeInterval(60 * 60 * 6),
                donanteId: usuarioDonante.id,
                donanteNombre: "Mercado Comunitario Norte",
                donanteTipo: "Organización",
                distrito: "Ancón",
                direccionReferencia: "Módulo de atención solidaria",
                coordenada: coordenada4,
                distanciaKilometros: 7.3,
                imagenesURL: [URL(string: "foodlink-placeholder://verduras")!],
                estado: .disponible
            )
        ]
    }

    public static let usuarioReceptor = UsuarioResumen(
        id: UUID(uuidString: "30000000-0000-0000-0000-000000000001")!,
        nombre: "María López",
        correo: "maria@foodlink.pe",
        rol: .receptor
    )

    public static let usuarioDonante = UsuarioResumen(
        id: UUID(uuidString: "30000000-0000-0000-0000-000000000002")!,
        nombre: "Juan Pérez",
        correo: "juan@foodlink.pe",
        rol: .donante
    )

    public static let usuarioReceptorAlterno = UsuarioResumen(
        id: UUID(uuidString: "30000000-0000-0000-0000-000000000003")!,
        nombre: "Ana Torres",
        correo: "ana@foodlink.pe",
        rol: .receptor
    )

    public static let usuarioDonanteAlterno = UsuarioResumen(
        id: UUID(uuidString: "30000000-0000-0000-0000-000000000004")!,
        nombre: "Carlos Ruiz",
        correo: "carlos@foodlink.pe",
        rol: .donante
    )

    public static var solicitudes: [SolicitudDonacion] {
        let publicacion = publicaciones[0]
        return [
            SolicitudDonacion(
                id: UUID(uuidString: "40000000-0000-0000-0000-000000000001")!,
                publicacionId: publicacion.id,
                publicacionTitulo: publicacion.titulo,
                solicitanteId: usuarioReceptor.id,
                solicitanteNombre: "Centro Comunitario Ventanilla",
                cantidadSolicitada: 20,
                unidad: "unidades",
                beneficiariosEstimados: 35,
                mensaje: "Podemos recoger durante la tarde.",
                fechaRecojoPropuesta: Date().addingTimeInterval(60 * 60 * 3),
                estado: .pendiente,
                fechaCreacion: Date()
            )
        ]
    }

    public static var notificaciones: [Notificacion] {
        [
            Notificacion(
                id: UUID(uuidString: "50000000-0000-0000-0000-000000000001")!,
                tipo: "SOLICITUD",
                titulo: "Nueva solicitud recibida",
                mensaje: "Centro Comunitario Ventanilla solicitó una donación.",
                estado: .noLeida,
                fechaCreacion: Date()
            ),
            Notificacion(
                id: UUID(uuidString: "50000000-0000-0000-0000-000000000002")!,
                tipo: "DONACION",
                titulo: "Donación completada",
                mensaje: "La entrega fue confirmada correctamente.",
                estado: .leida,
                fechaCreacion: Date().addingTimeInterval(-7200)
            )
        ]
    }
}
