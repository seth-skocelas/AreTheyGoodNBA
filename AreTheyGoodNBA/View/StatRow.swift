//
//  StatRow.swift
//  AreTheyGoodNBA
//
//  Caption + right-aligned value, one VoiceOver element kept in sync.
//

import UIKit

class StatRow: UIView {

    let captionLabel = UILabel()
    let valueLabel = UILabel()

    init(caption: String) {
        super.init(frame: .zero)
        isAccessibilityElement = true

        captionLabel.text = caption
        captionLabel.font = Theme.body(15)
        captionLabel.textColor = Theme.textSecondary
        captionLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(captionLabel)

        valueLabel.font = Theme.title(15)
        valueLabel.textColor = Theme.textPrimary
        valueLabel.textAlignment = .right
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(valueLabel)

        NSLayoutConstraint.activate([
            captionLabel.leadingAnchor.constraint(equalTo: leadingAnchor),
            captionLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            valueLabel.leadingAnchor.constraint(greaterThanOrEqualTo: captionLabel.trailingAnchor, constant: 8),
            valueLabel.trailingAnchor.constraint(equalTo: trailingAnchor),
            valueLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            topAnchor.constraint(equalTo: captionLabel.topAnchor),
            bottomAnchor.constraint(equalTo: captionLabel.bottomAnchor),
        ])

        setValue("")
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func setValue(_ text: String) {
        valueLabel.text = text
        accessibilityLabel = "\(captionLabel.text ?? ""): \(text)"
    }

    func setValueColor(_ color: UIColor) {
        valueLabel.textColor = color
    }

    func setCaptionColor(_ color: UIColor) {
        captionLabel.textColor = color
    }
}
