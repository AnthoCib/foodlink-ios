//
//  OnboardingViewController.swift
//  FoodLinkApp
//
//  Created by XCODE on 1/08/26.
//
import UIKit
import FoodLinkCore


final class OnboardingViewController: UIViewController {

    private var viewModel: OnboardingViewModel?

    
  
    @IBOutlet weak var imagenIlustracion: UIImageView!
    
    @IBOutlet weak var btnOmitir: BotonTexto!
    @IBOutlet weak var btnContinuar: BotonPrimario!
    
    func configurar(viewModel: OnboardingViewModel) {
        self.viewModel = viewModel
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configurarInterfaz()

        
        ///Después, cuando implementes bien CoordinadorAplicacion, puedes volver a validar que el ViewModel exista.
        
        /*guard viewModel != nil else {
            assertionFailure(
                "OnboardingViewController no recibió su ViewModel"
            )
            return
        }*/
    }

    private func configurarInterfaz() {
        
        view.backgroundColor = .systemBackground
        
        imagenIlustracion.contentMode = .scaleAspectFit
        imagenIlustracion.isHidden = imagenIlustracion.image == nil
        btnContinuar.configuration?.title = "Continuar"
        btnOmitir.configuration?.title = "Omitir"
    }
    
    @IBAction private func tocarContinuar(_ sender: Any) {
        print("Botón Continuar presionado")
    }
    
    @IBAction private func tocarOmitir(_ sender: Any) {
        print("Botón Omitir presionado")
    }
}
