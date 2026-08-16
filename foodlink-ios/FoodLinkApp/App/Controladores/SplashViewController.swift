//
//  SplashViewController.swift
//  FoodLinkApp
//
//  Created by XCODE on 1/08/26.
//
import UIKit
import FoodLinkCore


final class SplashViewController: UIViewController {

    var viewModel: SplashViewModel?

    override func viewDidLoad() {
        super.viewDidLoad()

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.performSegue(
                withIdentifier: "irAOnboarding",
                sender: nil
            )
        }
    }
}
