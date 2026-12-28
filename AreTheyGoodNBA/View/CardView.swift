//
//  CardView.swift
//  AreTheyGoodNBA
//
//  Rounded surface container with an optional title + hairline.
//

import UIKit

class CardView: UIView {

    let titleLabel = UILabel()
    let contentStack = UIStackView()
    private let hairline = UIView()

    init(title: String? = nil) {
        super.init(frame: .zero)
        backgroundColor = Theme.surface
        layer.cornerRadius = Theme.cardRadius
        translatesAutoresizingMaskIntoConstraints = false

        let vstack = UIStackView()
        vstack.axis = .vertical
        vstack.spacing = Theme.cardPadding
        vstack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(vstack)

        if title != nil {
            titleLabel.font = Theme.title(15)
            titleLabel.textColor = Theme.textPrimary
            titleLabel.isHidden = true
            hairline.backgroundColor = Theme.surfaceRaised
            hairline.isHidden = true
            hairline.translatesAutoresizingMaskIntoConstraints = false
            hairline.heightAnchor.constraint(equalToConstant: 1).isActive = true
            vstack.addArrangedSubview(titleLabel)
            vstack.addArrangedSubview(hairline)
        }

        contentStack.axis = .vertical
        contentStack.spacing = Theme.rowSpacing
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        vstack.addArrangedSubview(contentStack)

        NSLayoutConstraint.activate([
            vstack.topAnchor.constraint(equalTo: topAnchor, constant: Theme.cardPadding),
            vstack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Theme.cardPadding),
            vstack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Theme.cardPadding),
            vstack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -Theme.cardPadding),
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func setTitle(_ text: String) {
        titleLabel.text = text
        setTitleVisible(true)
    }

    func setTitleVisible(_ visible: Bool) {
        titleLabel.isHidden = !visible
        hairline.isHidden = !visible
    }
}
