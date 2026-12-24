//
//  ErrorStateView.swift
//  AreTheyGoodNBA
//
//  Designed error/empty state for the UI overhaul (Part 2): dim overlay with a
//  centered card — icon, message, optional retry. Replaces bare UIAlertController
//  error paths in SelectVC.
//

import UIKit

class ErrorStateView: UIView {

    private let message: String
    private let retry: (() -> Void)?

    init(message: String, retry: (() -> Void)? = nil) {
        self.message = message
        self.retry = retry
        super.init(frame: .zero)
        backgroundColor = UIColor.black.withAlphaComponent(0.4)

        let icon = UIImageView(image: UIImage(systemName: "exclamationmark.triangle.fill"))
        icon.tintColor = Theme.verdictNo
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false
        icon.heightAnchor.constraint(equalToConstant: 40).isActive = true
        icon.widthAnchor.constraint(equalToConstant: 40).isActive = true

        let label = UILabel()
        label.text = message
        label.font = Theme.Font.body
        label.textColor = Theme.textPrimary
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        label.preferredMaxLayoutWidth = 260

        let stack = UIStackView(arrangedSubviews: [icon, label])
        stack.axis = .vertical
        stack.spacing = 14
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false

        if let retry = retry {
            let button = UIButton(type: .system)
            button.setTitle("Retry", for: .normal)
            button.setTitleColor(Theme.accent, for: .normal)
            button.titleLabel?.font = Theme.Font.body
            button.translatesAutoresizingMaskIntoConstraints = false
            button.addAction(UIAction { _ in retry() }, for: .touchUpInside)
            stack.addArrangedSubview(button)
        }

        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor),
            label.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 32),
            label.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -32),
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Adds the overlay to `view` and pins it to all edges.
    func install(in view: UIView) {
        translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(self)
        NSLayoutConstraint.activate([
            topAnchor.constraint(equalTo: view.topAnchor),
            leadingAnchor.constraint(equalTo: view.leadingAnchor),
            trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
    }
}
