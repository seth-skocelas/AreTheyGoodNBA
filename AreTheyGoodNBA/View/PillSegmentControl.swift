//
//  PillSegmentControl.swift
//  AreTheyGoodNBA
//
//  Rounded track with a white pill on the selected segment (mockup league /
//  season-career / regular-playoffs toggles).
//

import UIKit

class PillSegmentControl: UIView {

    private let stack = UIStackView()
    private var buttons: [UIButton] = []
    private(set) var selectedIndex = 0
    var onSelect: ((Int) -> Void)?

    init(titles: [String]) {
        super.init(frame: .zero)
        backgroundColor = .clear
        layer.cornerRadius = Theme.pillHeight / 2
        translatesAutoresizingMaskIntoConstraints = false
        heightAnchor.constraint(equalToConstant: Theme.pillHeight).isActive = true

        stack.distribution = .fillEqually
        stack.spacing = 4
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 3),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -3),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 3),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -3),
        ])

        // Insert every segment before setting any title (ordering trap).
        for _ in titles {
            let b = UIButton(type: .system)
            b.layer.cornerRadius = (Theme.pillHeight - 6) / 2
            b.clipsToBounds = true
            b.addTarget(self, action: #selector(tap(_:)), for: .touchUpInside)
            buttons.append(b)
            stack.addArrangedSubview(b)
        }
        for (i, t) in titles.enumerated() {
            buttons[i].setTitle(t, for: .normal)
        }

        select(0)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    @objc private func tap(_ sender: UIButton) {
        guard let i = buttons.firstIndex(of: sender) else { return }
        select(i)
    }

    func setTitle(_ title: String, at index: Int) {
        guard buttons.indices.contains(index) else { return }
        buttons[index].setTitle(title, for: .normal)
    }

    func select(_ index: Int) {
        selectedIndex = index
        for (i, b) in buttons.enumerated() {
            if i == index {
                b.backgroundColor = .white
                b.setTitleColor(Theme.accentOn, for: .normal)
            } else {
                b.backgroundColor = UIColor(white: 0.10, alpha: 1)
                b.setTitleColor(UIColor(white: 0.45, alpha: 1), for: .normal)
            }
            b.titleLabel?.font = Theme.button(15)
        }
        onSelect?(index)
    }
}
