//
//  Theme.swift
//  AreTheyGoodNBA
//
//  Design system for the UI overhaul (UI-OVERHAUL-PLAN.md Part 1).
//  Semantic colors adapt to light/dark; typography scales with Dynamic Type.
//

import UIKit

enum Theme {

    // MARK: - Colors

    /// App-wide accent. Swap this single constant to re-brand (e.g. NBA orange).
    static let accent = UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor(red: 0.35, green: 0.62, blue: 1.0, alpha: 1)   // brighter blue for dark surfaces
            : UIColor(red: 0.0, green: 0.478, blue: 1.0, alpha: 1)   // current brand blue
    }

    static var appBackground: UIColor { .systemBackground }
    static var cardSurface: UIColor { .secondarySystemBackground }
    static var textPrimary: UIColor { .label }
    static var textSecondary: UIColor { .secondaryLabel }
    static var hairline: UIColor { .separator }

    // Verdict semantics (Part 5)
    static var verdictYes: UIColor { .systemGreen }
    static var verdictNo: UIColor { .systemRed }
    static var verdictNeutral: UIColor { .systemGray }

    // MARK: - Typography

    enum Font {
        static var hero: UIFont {
            UIFontMetrics(forTextStyle: .largeTitle).scaledFont(for: .systemFont(ofSize: 34, weight: .bold))
        }
        static var cardTitle: UIFont {
            UIFontMetrics(forTextStyle: .headline).scaledFont(for: .systemFont(ofSize: 20, weight: .semibold))
        }
        static var body: UIFont {
            UIFontMetrics(forTextStyle: .body).scaledFont(for: .systemFont(ofSize: 17))
        }
        static var caption: UIFont {
            UIFontMetrics(forTextStyle: .caption1).scaledFont(for: .systemFont(ofSize: 13))
        }
        static var verdict: UIFont {
            UIFontMetrics(forTextStyle: .largeTitle).scaledFont(for: .systemFont(ofSize: 48, weight: .heavy))
        }
    }

    // MARK: - Metrics

    static let cardCornerRadius: CGFloat = 16
    static let cardPadding: CGFloat = 16
}
