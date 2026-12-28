//
//  Theme.swift
//  AreTheyGoodNBA
//
//  Design tokens extracted from the redesign mockups (AreTheyGood redesign.pdf).
//

import UIKit

enum Theme {

    // MARK: - Colors

    static let bg = UIColor(red: 0x0D / 255.0, green: 0x14 / 255.0, blue: 0x24 / 255.0, alpha: 1)
    static let surface = UIColor(red: 0x1B / 255.0, green: 0x24 / 255.0, blue: 0x33 / 255.0, alpha: 1)
    static let surfaceRaised = UIColor(red: 0x2A / 255.0, green: 0x3A / 255.0, blue: 0x57 / 255.0, alpha: 1)
    static let accent = UIColor(red: 0xE8 / 255.0, green: 0x8A / 255.0, blue: 0x4E / 255.0, alpha: 1)
    static let accentOn = UIColor(red: 0x0D / 255.0, green: 0x14 / 255.0, blue: 0x24 / 255.0, alpha: 1)
    static let link = UIColor(red: 0x5B / 255.0, green: 0x9B / 255.0, blue: 0xD5 / 255.0, alpha: 1)
    static let slate = UIColor(red: 0x3A / 255.0, green: 0x4A / 255.0, blue: 0x6B / 255.0, alpha: 1)
    static let textPrimary = UIColor.white
    static let textSecondary = UIColor(red: 0x8A / 255.0, green: 0x94 / 255.0, blue: 0xA6 / 255.0, alpha: 1)

    // MARK: - Fonts

    static func display(_ size: CGFloat) -> UIFont { UIFont.systemFont(ofSize: size, weight: .black) }
    static func title(_ size: CGFloat) -> UIFont { UIFont.systemFont(ofSize: size, weight: .bold) }
    static func button(_ size: CGFloat) -> UIFont { UIFont.systemFont(ofSize: size, weight: .bold) }
    static func body(_ size: CGFloat) -> UIFont { UIFont.systemFont(ofSize: size, weight: .regular) }
    static func caption(_ size: CGFloat) -> UIFont { UIFont.systemFont(ofSize: size, weight: .regular) }

    // MARK: - Metrics

    static let margin: CGFloat = 20
    static let cardPadding: CGFloat = 16
    static let rowSpacing: CGFloat = 12
    static let cardRadius: CGFloat = 18
    static let buttonRadius: CGFloat = 14
    static let pillHeight: CGFloat = 44
    static let buttonHeight: CGFloat = 54
}
