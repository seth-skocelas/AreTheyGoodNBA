//
//  ErrorStateView.swift
//  AreTheyGoodNBA
//
//  Full-view error overlay: icon + message + retry. Replaces bare
//  UIAlertController error paths (copy preserved from the original alerts).
//

import UIKit

class ErrorStateView: UIView {

    private let iconLabel = UILabel()
    private let titleLabel = UILabel()
    private let messageLabel = UILabel()
    private let retryButton = UIButton(type: .system)
    private let closeButton = UIButton(type: .system)
    private var retry: (() -> Void)?

    private init() {
        super.init(frame: .zero)
        backgroundColor = UIColor.black.withAlphaComponent(0.7)
        translatesAutoresizingMaskIntoConstraints = false

        let card = UIView()
        card.backgroundColor = Theme.surface
        card.layer.cornerRadius = Theme.cardRadius
        card.translatesAutoresizingMaskIntoConstraints = false
        addSubview(card)

        iconLabel.text = "!"
        iconLabel.font = Theme.display(28)
        iconLabel.textColor = Theme.accent
        iconLabel.textAlignment = .center
        iconLabel.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(iconLabel)

        titleLabel.font = Theme.title(18)
        titleLabel.textColor = Theme.textPrimary
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(titleLabel)

        messageLabel.font = Theme.body(15)
        messageLabel.textColor = Theme.textSecondary
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(messageLabel)

        retryButton.setTitle("Retry", for: .normal)
        retryButton.setTitleColor(Theme.accentOn, for: .normal)
        retryButton.backgroundColor = Theme.accent
        retryButton.titleLabel?.font = Theme.button(16)
        retryButton.layer.cornerRadius = Theme.buttonRadius
        retryButton.translatesAutoresizingMaskIntoConstraints = false
        retryButton.heightAnchor.constraint(equalToConstant: 48).isActive = true
        retryButton.addTarget(self, action: #selector(fireRetry), for: .touchUpInside)
        card.addSubview(retryButton)

        closeButton.setTitle("Close", for: .normal)
        closeButton.setTitleColor(Theme.textPrimary, for: .normal)
        closeButton.backgroundColor = Theme.slate
        closeButton.titleLabel?.font = Theme.button(16)
        closeButton.layer.cornerRadius = Theme.buttonRadius
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.heightAnchor.constraint(equalToConstant: 48).isActive = true
        closeButton.addTarget(self, action: #selector(fireClose), for: .touchUpInside)
        card.addSubview(closeButton)

        NSLayoutConstraint.activate([
            centerXAnchor.constraint(equalTo: centerXAnchor),
            centerYAnchor.constraint(equalTo: centerYAnchor),
            card.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Theme.margin),
            card.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Theme.margin),
            card.centerYAnchor.constraint(equalTo: centerYAnchor),
            iconLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: Theme.cardPadding),
            iconLabel.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: iconLabel.bottomAnchor, constant: 10),
            titleLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: Theme.cardPadding),
            titleLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -Theme.cardPadding),
            messageLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            messageLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: Theme.cardPadding),
            messageLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -Theme.cardPadding),
            retryButton.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 16),
            retryButton.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: Theme.cardPadding),
            retryButton.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -Theme.cardPadding),
            closeButton.topAnchor.constraint(equalTo: retryButton.bottomAnchor, constant: 10),
            closeButton.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: Theme.cardPadding),
            closeButton.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -Theme.cardPadding),
            closeButton.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -Theme.cardPadding),
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    @objc private func fireRetry() {
        removeFromSuperview()
        retry?()
    }

    @objc private func fireClose() {
        removeFromSuperview()
    }

    /// Adds the overlay to `view` and pins it to its edges.
    static func install(in view: UIView, title: String, message: String, retry: (() -> Void)? = nil) {
        let error = ErrorStateView()
        error.titleLabel.text = title
        error.messageLabel.text = message
        error.retry = retry
        error.retryButton.isHidden = retry == nil
        view.addSubview(error)
        NSLayoutConstraint.activate([
            error.topAnchor.constraint(equalTo: view.topAnchor),
            error.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            error.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            error.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
    }
}
