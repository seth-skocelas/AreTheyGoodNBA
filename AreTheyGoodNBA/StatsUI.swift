//
//  StatsUI.swift
//  AreTheyGoodNBA
//
//  UI overhaul Part 6: shared stat-row and segment builders for the stats screens.
//

import UIKit

/// A stat row: caption + right-aligned value, with a VoiceOver label kept in sync.
final class StatRow {

    let stack: UIStackView
    let value: UILabel
    private let title: String

    init(_ title: String) {
        self.title = title

        let titleLabel = UILabel()
        titleLabel.font = Theme.Font.caption
        titleLabel.textColor = Theme.textSecondary
        titleLabel.text = title
        titleLabel.adjustsFontForContentSizeCategory = true

        value = UILabel()
        value.font = Theme.Font.body
        value.textColor = Theme.textPrimary
        value.textAlignment = .right
        value.adjustsFontForContentSizeCategory = true
        value.setContentHuggingPriority(.defaultLow, for: .horizontal)

        stack = UIStackView(arrangedSubviews: [titleLabel, value])
        stack.axis = .horizontal
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.isAccessibilityElement = true
    }

    func set(_ text: String) {
        value.text = text
        stack.accessibilityLabel = "\(title): \(text)"
    }
}

enum StatsUI {

    /// A label/value row: caption on the left, value right-aligned.
    static func row(_ titleText: String) -> (UIStackView, UILabel) {
        let titleLabel = UILabel()
        titleLabel.font = Theme.Font.caption
        titleLabel.textColor = Theme.textSecondary
        titleLabel.text = titleText

        let valueLabel = UILabel()
        valueLabel.font = Theme.Font.body
        valueLabel.textColor = Theme.textPrimary
        valueLabel.textAlignment = .right
        valueLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)

        let stack = UIStackView(arrangedSubviews: [titleLabel, valueLabel])
        stack.axis = .horizontal
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        return (stack, valueLabel)
    }

    static func segment(titles: [String]) -> UISegmentedControl {
        let segment = UISegmentedControl()
        for (index, title) in titles.enumerated() {
            segment.insertSegment(withTitle: title, at: index, animated: false)
        }
        segment.selectedSegmentIndex = 0
        return segment
    }
}
