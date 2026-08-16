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
    private var alFinalizar: (() -> Void)?

    
  
    @IBOutlet weak var imagenIlustracion: UIImageView!
    
    @IBOutlet weak var btnOmitir: BotonTexto!
    @IBOutlet weak var btnContinuar: BotonPrimario!
    
    func configurar(
        viewModel: OnboardingViewModel,
        alFinalizar: @escaping () -> Void
    ) {
        self.viewModel = viewModel
        self.alFinalizar = alFinalizar
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configurarInterfaz()
        guard let viewModel else {
            assertionFailure("OnboardingViewController no recibió su ViewModel.")
            return
        }
        viewModel.alCambiarPagina = { [weak self] pagina in
            self?.actualizarPagina(pagina)
        }
        viewModel.alFinalizar = { [weak self] in
            self?.alFinalizar?()
        }
    }

    private func configurarInterfaz() {
        
        view.backgroundColor = .systemBackground
        
        imagenIlustracion.contentMode = .scaleAspectFit
        imagenIlustracion.isHidden = imagenIlustracion.image == nil
        btnContinuar.configuration?.title = "Continuar"
        btnOmitir.configuration?.title = "Omitir"
    }
    
    @IBAction private func tocarContinuar(_ sender: Any) {
        viewModel?.siguiente()
    }
    
    @IBAction private func tocarOmitir(_ sender: Any) {
        viewModel?.omitir()
    }

    override func shouldPerformSegue(withIdentifier identifier: String, sender: Any?) -> Bool {
        false
    }

    private func actualizarPagina(_ pagina: Int) {
        let esUltima = pagina == (viewModel?.totalPaginas ?? 1) - 1
        btnContinuar.configuration?.title = esUltima ? "Empezar" : "Continuar"
    }
}
