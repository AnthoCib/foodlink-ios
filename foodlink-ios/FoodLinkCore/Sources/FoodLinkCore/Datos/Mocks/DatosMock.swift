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

    public static var categorias: [CategoriaAlimento] {
        [categoriaPanaderia, categoriaComidas, categoriaFrutas]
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
                donanteNombre: "Mercado Solidario",
                donanteTipo: "Organización",
                distrito: "Ventanilla",
                coordenada: coordenada3,
                distanciaKilometros: 1.2,
                imagenesURL: [URL(string: "foodlink-asset://publicacion-frutas")!],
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

    public static var solicitudes: [SolicitudDonacion] {
        let publicacion = publicaciones[0]
        return [
            SolicitudDonacion(
                id: UUID(uuidString: "40000000-0000-0000-0000-000000000001")!,
                publicacionId: publicacion.id,
                publicacionTitulo: publicacion.titulo,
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
