//
//  BackLinkButton.swift
//  AreTheyGoodNBA
//
//  Top-left "‹ Label" navigation link (mockup back links).
//

import UIKit

class BackLinkButton: UIButton {

    var action: (() -> Void)?

    init(label: String) {
        super.init(frame: .zero)
        setTitle("‹ \(label)", for: .normal)
        setTitleColor(Theme.link, for: .normal)
        titleLabel?.font = Theme.button(16)
        contentEdgeInsets = UIEdgeInsets(top: 4, left: 0, bottom: 4, right: 8)
        addTarget(self, action: #selector(fire), for: .touchUpInside)
        translatesAutoresizingMaskIntoConstraints = false
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    @objc private func fire() { action?() }
}
