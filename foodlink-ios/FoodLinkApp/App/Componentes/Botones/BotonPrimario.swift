//
//  BotonPrimario.swift
//  FoodLinkApp
//
//  Created by XCODE on 25/07/26.
//

import UIKit

final class BotonPrimario: UIButton {

    override init(frame: CGRect) {
        super.init(frame: frame)
        configurar()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configurar()
    }

    private func configurar() {
        var configuracion = UIButton.Configuration.filled()

        configuracion.baseBackgroundColor = UIColor(
            red: 7 / 255,
            green: 133 / 255,
            blue: 44 / 255,
            alpha: 1
        )

        configuracion.baseForegroundColor = .white

        configuracion.cornerStyle = .medium

        configuracion.contentInsets = NSDirectionalEdgeInsets(
            top: 14,
            leading: 20,
            bottom: 14,
            trailing: 20
        )

        configuration = configuracion

        titleLabel?.font = .systemFont(
            ofSize: 16,
            weight: .semibold
        )
    }
}
