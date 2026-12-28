//
//  AvatarView.swift
//  AreTheyGoodNBA
//
//  Circular entity avatar: picture when it loaded, initials as fallback.
//

import UIKit

class AvatarView: UIView {

    private let imageView = UIImageView()
    private let initialsLabel = UILabel()

    init(image: UIImage?, initials: String, ringColor: UIColor? = nil, size: CGFloat = 56) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        widthAnchor.constraint(equalToConstant: size).isActive = true
        heightAnchor.constraint(equalToConstant: size).isActive = true
        backgroundColor = Theme.slate
        layer.cornerRadius = size / 2
        clipsToBounds = true
        if let ring = ringColor {
            layer.borderWidth = 3
            layer.borderColor = ring.cgColor
        }

        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(imageView)

        initialsLabel.font = Theme.title(18)
        initialsLabel.textColor = Theme.textPrimary
        initialsLabel.textAlignment = .center
        initialsLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(initialsLabel)

        NSLayoutConstraint.activate([
            initialsLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            initialsLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            imageView.topAnchor.constraint(equalTo: topAnchor),
            imageView.bottomAnchor.constraint(equalTo: bottomAnchor),
            imageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: trailingAnchor),
        ])

        set(image: image, initials: initials)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func set(image: UIImage?, initials: String) {
        initialsLabel.text = initials
        if let image = image, image.size != .zero {
            imageView.image = image
            imageView.isHidden = false
            initialsLabel.isHidden = true
        } else {
            imageView.isHidden = true
            initialsLabel.isHidden = false
        }
    }

    static func initials(for name: String) -> String {
        let parts = name.split(separator: " ")
        if parts.count >= 2 {
            return "\(parts[0].prefix(1))\(parts[1].prefix(1))".uppercased()
        }
        return String(name.prefix(2)).uppercased()
    }
}
