# Guía para construir las 15 pantallas con Storyboard

## 1. Crear el Storyboard

En Xcode:

1. `File > New > File > Storyboard`.
2. Nombre: `Main.storyboard`.
3. En `Info.plist`, agrega `UIMainStoryboardFile = Main` si decides que el Storyboard sea la entrada principal.
4. También puedes conservar el `CoordinadorAplicacion` y cargar escenas mediante sus Storyboard ID.

## 2. Clases y ViewModels

| Pantalla | ViewModel disponible |
|---|---|
| Splash | `SplashViewModel` |
| Onboarding | `OnboardingViewModel` |
| Login | `InicioSesionViewModel` |
| Inicio receptor | `InicioReceptorViewModel` |
| Explorar | `ExplorarViewModel` |
| Filtros | `FiltrosViewModel` |
| Detalle | `DetalleAlimentoViewModel` |
| Mapa | `MapaViewModel` |
| Solicitar donación | `SolicitarDonacionViewModel` |
| Mis solicitudes | `MisSolicitudesViewModel` |
| Inicio donante | `InicioDonanteViewModel` |
| Publicar alimento | `PublicarAlimentoViewModel` |
| Solicitudes recibidas | `SolicitudesRecibidasViewModel` |
| Notificaciones | `NotificacionesViewModel` |
| Perfil | `PerfilViewModel` |

## 3. Componentes UIKit sugeridos

- Listados: `UITableView` o `UICollectionView`.
- Categorías horizontales: `UICollectionView`.
- Filtros: `UISheetPresentationController`.
- Mapa: `MKMapView`.
- Formularios: `UIScrollView` + `UIStackView`.
- Navegación principal: `UITabBarController`.
- Imágenes: `PHPickerViewController` y `UIImagePickerController`.
- Carga: `UIActivityIndicatorView`.
- Mensajes: `UIAlertController`.

## 4. Patrón de enlace

Cada ViewController debe:

1. Recibir su ViewModel desde el coordinador o contenedor de dependencias.
2. Configurar cierres como `alCambiarEstado` en `viewDidLoad`.
3. Actualizar UIKit únicamente dentro de esos cierres.
4. Ejecutar operaciones asíncronas con `Task`.
5. No llamar directamente a `URLSession` ni colocar reglas de negocio en el ViewController.

Ejemplo:

```swift
viewModel.alCambiarEstado = { [weak self] estado in
    guard let self else { return }
    switch estado {
    case .cargando:
        indicador.startAnimating()
    case .exito(let publicaciones):
        self.publicaciones = publicaciones
        tabla.reloadData()
        indicador.stopAnimating()
    case .error(let mensaje):
        indicador.stopAnimating()
        mostrarAlerta(mensaje)
    case .inactivo:
        break
    }
}

Task { await viewModel.cargar() }
```

## 5. Modo mock y modo real

Durante la construcción visual usa:

```swift
let dependencias = ContenedorDependencias.mocks()
```

Cuando el backend esté accesible:

```swift
let dependencias = ContenedorDependencias.remoto(
    urlBase: URL(string: "https://api.foodlink.com")!
)
```

Para producción reemplaza `AlmacenSesionMemoria` por `AlmacenSesionKeychain` dentro del contenedor iOS.
