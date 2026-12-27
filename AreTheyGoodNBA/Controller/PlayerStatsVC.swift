//
//  PlayerStatsVC.swift
//  AreTheyGoodNBA
//
//  Created by Seth Skocelas on 4/1/18.
//  Copyright © 2018 Seth Skocelas. All rights reserved.
//
//  UI overhaul Part 6: themed stat cards (Traditional/Advanced), restyled
//  Regular Season/Playoffs segment, circular headshot, ErrorStateView.
//

import UIKit

class PlayerStatsVC: UIViewController {

    var currentPlayer: Player?
    var playerStatsTuple: PlayerStatsTuple?
    var statDuration: StatDuration?

    // UI
    private let headshot = UIImageView()
    private let playerNameLabel = UILabel()
    private let metaLabel = UILabel()
    private var segment: UISegmentedControl!
    private let tradCard = CardView(title: "Traditional")
    private let advCard = CardView(title: "Advanced")
    private let compareButton = UIButton(type: .system)
    private let errorView = ErrorStateView(message: "No stats available for this selection.")

    // Stat value labels
    private var gamesPlayed: StatRow!
    private var minutesPlayed: StatRow!
    private var fieldGoalPercent: StatRow!
    private var threePointPercent: StatRow!
    private var freeThrowPercent: StatRow!
    private var fieldGoalAttempts: StatRow!
    private var threePointAttempts: StatRow!
    private var points: StatRow!
    private var rebounds: StatRow!
    private var assists: StatRow!
    private var turnovers: StatRow!
    private var plusMinusRow: StatRow!
    private var offRating: StatRow!
    private var defRating: StatRow!
    private var netRating: StatRow!
    private var usage: StatRow!
    private var effectiveFG: StatRow!
    private var trueShooting: StatRow!
    private var pace: StatRow!
    private var pie: StatRow!

    override func viewDidLoad() {

        super.viewDidLoad()

        // The storyboard scene keeps its stale subviews; drop them before building ours.
        view.subviews.forEach { $0.removeFromSuperview() }

        currentPlayer = playerStatsTuple?.player
        statDuration = playerStatsTuple?.statDuration

        view.backgroundColor = Theme.appBackground
        navigationController?.setNavigationBarHidden(false, animated: false)
        navigationItem.title = currentPlayer?.name

        buildUI()

        WebService.instance.playerGroup.notify(queue: .main) {
            self.setPlayerInfo()
            self.setPlayerStats()
            self.setClassTypeImage()
        }
    }

    // MARK: - UI

    private func buildUI() {

        headshot.contentMode = .scaleAspectFill
        headshot.clipsToBounds = true
        headshot.layer.cornerRadius = 36
        headshot.translatesAutoresizingMaskIntoConstraints = false
        headshot.widthAnchor.constraint(equalToConstant: 72).isActive = true
        headshot.heightAnchor.constraint(equalToConstant: 72).isActive = true

        playerNameLabel.font = Theme.Font.cardTitle
        playerNameLabel.textColor = Theme.textPrimary
        metaLabel.font = Theme.Font.caption
        metaLabel.textColor = Theme.textSecondary

        let infoCard = CardView()
        let infoRow = UIStackView(arrangedSubviews: [headshot, UIStackView(arrangedSubviews: [playerNameLabel, metaLabel])])
        infoRow.spacing = 14
        infoRow.alignment = .center
        infoCard.contentStack.addArrangedSubview(infoRow)

        segment = StatsUI.segment(titles: ["Regular Season", "Playoffs"])
        segment.addTarget(self, action: #selector(segmentChanged), for: .valueChanged)

        func addRow(_ card: CardView, _ title: String, _ store: (StatRow) -> Void) {
            let row = StatRow(title)
            card.contentStack.addArrangedSubview(row.stack)
            store(row)
        }
        addRow(tradCard, "GP") { self.gamesPlayed = $0 }
        addRow(tradCard, "MIN") { self.minutesPlayed = $0 }
        addRow(tradCard, "FG%") { self.fieldGoalPercent = $0 }
        addRow(tradCard, "3P%") { self.threePointPercent = $0 }
        addRow(tradCard, "FT%") { self.freeThrowPercent = $0 }
        addRow(tradCard, "FGA") { self.fieldGoalAttempts = $0 }
        addRow(tradCard, "3PA") { self.threePointAttempts = $0 }
        addRow(tradCard, "PTS") { self.points = $0 }
        addRow(tradCard, "REB") { self.rebounds = $0 }
        addRow(tradCard, "AST") { self.assists = $0 }
        addRow(tradCard, "TO") { self.turnovers = $0 }
        plusMinusRow = StatRow("+/-")
        tradCard.contentStack.addArrangedSubview(plusMinusRow.stack)

        addRow(advCard, "ORtg") { self.offRating = $0 }
        addRow(advCard, "DRtg") { self.defRating = $0 }
        addRow(advCard, "NRtg") { self.netRating = $0 }
        addRow(advCard, "USG%") { self.usage = $0 }
        addRow(advCard, "eFG%") { self.effectiveFG = $0 }
        addRow(advCard, "TS%") { self.trueShooting = $0 }
        addRow(advCard, "PACE") { self.pace = $0 }
        addRow(advCard, "PIE") { self.pie = $0 }

        compareButton.setTitle("Compare", for: .normal)
        compareButton.setTitleColor(Theme.accent, for: .normal)
        compareButton.titleLabel?.font = Theme.Font.body
        compareButton.translatesAutoresizingMaskIntoConstraints = false
        compareButton.addAction(UIAction { [weak self] _ in self?.comparePressed() }, for: .touchUpInside)

        errorView.isHidden = true

        let stack = UIStackView(arrangedSubviews: [infoCard, segment, tradCard, advCard, compareButton])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false

        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(stack)
        view.addSubview(scroll)
        view.addSubview(errorView)

        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -16),
            stack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor, constant: -40),

            errorView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            errorView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            errorView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            errorView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
        ])
    }

    private func setPlayerInfo() {

        playerNameLabel.text = currentPlayer?.name

        var meta: [String] = []
        if let text = currentPlayer?.position, !text.isEmpty { meta.append(text) }
        if let text = currentPlayer?.jerseyNumber, !text.isEmpty { meta.append("#\(text)") }
        if let number = currentPlayer?.yearsExperience { meta.append("\(number) yrs") }
        if let text = currentPlayer?.startingYear { meta.append("since \(text)") }
        metaLabel.text = meta.joined(separator: " · ")
    }

    private func setPlayerStats() {

        var tradStats: TradStats!
        var advStats: AdvStats!

        if statDuration == StatDuration.CurrentSeason {

            if segment.selectedSegmentIndex == 0 {

                tradStats = (currentPlayer?.currentRegularSeasonTradStats)!
                advStats = (currentPlayer?.currentRegularSeasonAdvStats)!

            } else if segment.selectedSegmentIndex == 1 {

                tradStats = (currentPlayer?.currentPostSeasonTradStats)!
                advStats = (currentPlayer?.currentPostSeasonAdvStats)!

            }

        } else if statDuration == StatDuration.Career {

            if segment.selectedSegmentIndex == 0 {

                tradStats = (currentPlayer?.careerRegularSeasonTradStats)!
                advStats = (currentPlayer?.careerRegularSeasonAdvStats)!

            } else if segment.selectedSegmentIndex == 1 {

                tradStats = (currentPlayer?.careerPostSeasonTradStats)!
                advStats = (currentPlayer?.careerPostSeasonAdvStats)!

            }

        }

        if !(tradStats.isEmpty) || !(advStats.isEmpty) {

            errorView.isHidden = true

            gamesPlayed.set("\(tradStats.gamesPlayed)")
            minutesPlayed.set("\(tradStats.minutesPlayed.oneDecimalString)")
            threePointPercent.set("\(tradStats.threePointPercent.threeDecimalString)")
            fieldGoalPercent.set("\(tradStats.fieldGoalPercent.threeDecimalString)")
            freeThrowPercent.set("\(tradStats.freeThrowPercent.threeDecimalString)")
            fieldGoalAttempts.set("\(tradStats.fieldGoalAttempts.oneDecimalString)")
            threePointAttempts.set("\(tradStats.threePointAttempts.oneDecimalString)")
            points.set("\(tradStats.points.oneDecimalString)")
            rebounds.set("\(tradStats.rebounds.oneDecimalString)")
            assists.set("\(tradStats.assists.oneDecimalString)")
            turnovers.set("\(tradStats.turnovers.oneDecimalString)")

            if statDuration == StatDuration.CurrentSeason {
                plusMinusRow.stack.isHidden = false
                plusMinusRow.set("\(tradStats.plusMinus.oneDecimalString)")
            } else {
                plusMinusRow.stack.isHidden = true
            }

            offRating.set("\(advStats.offRating.oneDecimalString)")
            defRating.set("\(advStats.defRating.oneDecimalString)")
            netRating.set("\(advStats.netRating.oneDecimalString)")
            usage.set("\(advStats.usage.threeDecimalString)")
            effectiveFG.set("\(advStats.effectiveFG.threeDecimalString)")
            trueShooting.set("\(advStats.trueShooting.threeDecimalString)")
            pace.set("\(advStats.pace.threeDecimalString)")
            pie.set("\(advStats.PIE.threeDecimalString)")

        } else {
            errorView.isHidden = false
        }
    }

    private func setClassTypeImage() {

        if let player = currentPlayer {
            headshot.image = player.image.Image
        }
    }

    @objc private func segmentChanged() {

        setPlayerStats()

    }

    private func comparePressed() {

        self.performSegue(withIdentifier: "toSelectFromStats", sender: currentPlayer)
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {

        if segue.identifier == "toSelectFromStats" {
            if let destination = segue.destination as? MainVC {
                destination.modalPresentationStyle = .fullScreen
                destination.comparePlayer = currentPlayer
            }
        }

    }

}
