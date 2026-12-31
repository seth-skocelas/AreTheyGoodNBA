//
//  CheckRow.swift
//  AreTheyGoodNBA
//
//  Roster list row: avatar + name + orange checkmark when selected.
//

import UIKit

class CheckRow: UITableViewCell {

    static let id = "CheckRow"

    let avatar = AvatarView(image: nil, initials: "?", size: 40)
    let nameLabel = UILabel()
    let checkLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        selectionStyle = .none
        contentView.backgroundColor = .clear

        avatar.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(avatar)

        nameLabel.font = Theme.body(16)
        nameLabel.textColor = Theme.textPrimary
        nameLabel.numberOfLines = 2
        nameLabel.adjustsFontSizeToFitWidth = true
        nameLabel.minimumScaleFactor = 0.5
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(nameLabel)

        checkLabel.text = "✓"
        checkLabel.font = Theme.title(18)
        checkLabel.textColor = Theme.accent
        checkLabel.isHidden = true
        checkLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(checkLabel)

        NSLayoutConstraint.activate([
            avatar.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            avatar.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            nameLabel.leadingAnchor.constraint(equalTo: avatar.trailingAnchor, constant: 12),
            nameLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            checkLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
            checkLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            contentView.heightAnchor.constraint(greaterThanOrEqualToConstant: 56),
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(name: String, image: UIImage?, selected: Bool) {
        nameLabel.text = name
        avatar.set(image: image, initials: AvatarView.initials(for: name))
        checkLabel.isHidden = !selected
        isAccessibilityElement = true
        accessibilityLabel = selected ? "\(name), selected" : name
    }
}
