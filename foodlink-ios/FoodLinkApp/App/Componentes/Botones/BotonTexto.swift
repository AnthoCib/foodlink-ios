//
//  BotonTexto.swift
//  FoodLinkApp
//
//  Created by XCODE on 25/07/26.
//

import UIKit

final class BotonTexto: UIButton {

    override init(frame: CGRect) {
        super.init(frame: frame)
        configurar()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configurar()
    }

    private func configurar() {
        var configuracion = UIButton.Configuration.plain()

        configuracion.baseForegroundColor = .secondaryLabel

        configuracion.contentInsets = NSDirectionalEdgeInsets(
            top: 8,
            leading: 16,
            bottom: 8,
            trailing: 16
        )

        configuration = configuracion

        titleLabel?.font = .systemFont(
            ofSize: 15,
            weight: .regular
        )
    }
}
