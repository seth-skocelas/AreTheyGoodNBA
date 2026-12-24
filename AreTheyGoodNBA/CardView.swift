//
//  CardView.swift
//  AreTheyGoodNBA
//
//  Reusable card container for the UI overhaul (UI-OVERHAUL-PLAN.md Part 1):
//  themed surface, corner radius, optional title with hairline separator,
//  and a vertical content stack screens add subviews to.
//

import UIKit

class CardView: UIView {

    let titleLabel = UILabel()
    let contentStack = UIStackView()

    private let separator = UIView()

    init(title: String? = nil) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = Theme.cardSurface
        layer.cornerRadius = Theme.cardCornerRadius

        titleLabel.font = Theme.Font.cardTitle
        titleLabel.textColor = Theme.textPrimary
        titleLabel.isHidden = true

        separator.backgroundColor = Theme.hairline
        separator.isHidden = true

        contentStack.axis = .vertical
        contentStack.spacing = 12

        let stack = UIStackView(arrangedSubviews: [titleLabel, separator, contentStack])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)

        if let title = title {
            titleLabel.text = title
            titleLabel.isHidden = false
            separator.isHidden = false
        }

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor, constant: Theme.cardPadding),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Theme.cardPadding),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Theme.cardPadding),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -Theme.cardPadding),
            separator.heightAnchor.constraint(equalToConstant: 1.0 / 300.0),
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
