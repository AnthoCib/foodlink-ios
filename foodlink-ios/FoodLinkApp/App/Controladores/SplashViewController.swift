//
//  SplashViewController.swift
//  FoodLinkApp
//
//  Created by XCODE on 1/08/26.
//
import UIKit
import FoodLinkCore


final class SplashViewController: UIViewController {

    private var viewModel: SplashViewModel?
    private var alResolverRuta: ((RutaInicial) -> Void)?

    func configurar(
        viewModel: SplashViewModel,
        alResolverRuta: @escaping (RutaInicial) -> Void
    ) {
        self.viewModel = viewModel
        self.alResolverRuta = alResolverRuta
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        guard let viewModel else {
            assertionFailure("SplashViewController no recibió su ViewModel.")
            return
        }

        viewModel.alCambiarEstado = { [weak self] estado in
            guard case .exito(let ruta) = estado else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                self?.alResolverRuta?(ruta)
            }
        }
        viewModel.iniciar()
    }
}
