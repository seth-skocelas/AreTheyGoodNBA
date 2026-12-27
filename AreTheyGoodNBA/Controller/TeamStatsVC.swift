//
//  TeamStatsVC.swift
//  AreTheyGoodNBA
//
//  Created by Seth Skocelas on 4/1/18.
//  Copyright © 2018 Seth Skocelas. All rights reserved.
//
//  UI overhaul Part 6: themed stat cards, restyled segment, rounded logo,
//  franchise card for career view, ErrorStateView.
//

import UIKit

class TeamStatsVC: UIViewController {

    var currentTeam: Team?
    var statDuration: StatDuration?
    var teamStatsTuple: TeamStatsTuple?

    // UI
    private let teamLogo = UIImageView()
    private let teamNameLabel = UILabel()
    private let metaLabel = UILabel()
    private var segment: UISegmentedControl!
    private let seasonCard = CardView(title: "Season")
    private let franchiseCard = CardView(title: "Franchise")
    private let errorView = ErrorStateView(message: "No stats available for this selection.")

    // Stat value labels
    private var fieldGoalPercent: StatRow!
    private var threePointPercent: StatRow!
    private var fieldGoalsMade: StatRow!
    private var threePointsMade: StatRow!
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
    private var effectiveFG: StatRow!
    private var trueShooting: StatRow!
    private var pace: StatRow!
    private var pie: StatRow!
    private var wins: StatRow!
    private var losses: StatRow!
    private var winPercentage: StatRow!
    private var playoffApperances: StatRow!
    private var divisionTitles: StatRow!
    private var conferenceTitles: StatRow!
    private var leagueTitles: StatRow!

    override func viewDidLoad() {
        super.viewDidLoad()

        // The storyboard scene keeps its stale subviews; drop them before building ours.
        view.subviews.forEach { $0.removeFromSuperview() }

        currentTeam = teamStatsTuple?.team
        statDuration = teamStatsTuple?.statDuration

        view.backgroundColor = Theme.appBackground
        navigationController?.setNavigationBarHidden(false, animated: false)
        navigationItem.title = currentTeam?.teamName

        buildUI()

        WebService.instance.teamGroup.notify(queue: .main) {

            self.setTeamInfo()
            self.setTeamLogo()

            if self.statDuration == StatDuration.CurrentSeason {

                self.setTeamSeasonStats()

            } else if self.statDuration == StatDuration.Career {

                self.setTeamCareerStats()

            }

        }
    }

    // MARK: - UI

    private func buildUI() {

        teamLogo.contentMode = .scaleAspectFit
        teamLogo.clipsToBounds = true
        teamLogo.layer.cornerRadius = 12
        teamLogo.translatesAutoresizingMaskIntoConstraints = false
        teamLogo.widthAnchor.constraint(equalToConstant: 72).isActive = true
        teamLogo.heightAnchor.constraint(equalToConstant: 72).isActive = true

        teamNameLabel.font = Theme.Font.cardTitle
        teamNameLabel.textColor = Theme.textPrimary
        metaLabel.font = Theme.Font.caption
        metaLabel.textColor = Theme.textSecondary

        let infoCard = CardView()
        let infoRow = UIStackView(arrangedSubviews: [teamLogo, UIStackView(arrangedSubviews: [teamNameLabel, metaLabel])])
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
        addRow(seasonCard, "FG%") { self.fieldGoalPercent = $0 }
        addRow(seasonCard, "3P%") { self.threePointPercent = $0 }
        addRow(seasonCard, "FG3M") { self.fieldGoalsMade = $0 }
        addRow(seasonCard, "3PM") { self.threePointsMade = $0 }
        addRow(seasonCard, "FGA") { self.fieldGoalAttempts = $0 }
        addRow(seasonCard, "3PA") { self.threePointAttempts = $0 }
        addRow(seasonCard, "PTS") { self.points = $0 }
        addRow(seasonCard, "REB") { self.rebounds = $0 }
        addRow(seasonCard, "AST") { self.assists = $0 }
        addRow(seasonCard, "TO") { self.turnovers = $0 }
        plusMinusRow = StatRow("+/-")
        seasonCard.contentStack.addArrangedSubview(plusMinusRow.stack)
        addRow(seasonCard, "ORtg") { self.offRating = $0 }
        addRow(seasonCard, "DRtg") { self.defRating = $0 }
        addRow(seasonCard, "NRtg") { self.netRating = $0 }
        addRow(seasonCard, "eFG%") { self.effectiveFG = $0 }
        addRow(seasonCard, "TS%") { self.trueShooting = $0 }
        addRow(seasonCard, "PACE") { self.pace = $0 }
        addRow(seasonCard, "PIE") { self.pie = $0 }

        addRow(franchiseCard, "Wins") { self.wins = $0 }
        addRow(franchiseCard, "Losses") { self.losses = $0 }
        addRow(franchiseCard, "Win%") { self.winPercentage = $0 }
        addRow(franchiseCard, "PO Appearances") { self.playoffApperances = $0 }
        addRow(franchiseCard, "Division Titles") { self.divisionTitles = $0 }
        addRow(franchiseCard, "Conference Titles") { self.conferenceTitles = $0 }
        addRow(franchiseCard, "League Titles") { self.leagueTitles = $0 }

        errorView.isHidden = true

        let stack = UIStackView(arrangedSubviews: [infoCard, segment, seasonCard, franchiseCard])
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

    @objc private func segmentChanged() {
        setTeamInfo()
        setTeamSeasonStats()
    }

    private func setTeamInfo() {

        teamNameLabel.text = currentTeam?.teamName

        if statDuration == StatDuration.Career {

            var meta: [String] = []
            if let text = currentTeam?.startYear { meta.append("since \(text)") }
            if let number = currentTeam?.gamesPlayed { meta.append("\(number) GP") }
            metaLabel.text = meta.joined(separator: " · ")

        } else {

            var meta: [String] = []
            if let wins = currentTeam?.currentWins, let losses = currentTeam?.currentLosses {
                meta.append("\(wins)-\(losses)")
            }
            if let number = currentTeam?.currentRegularSeasonAdvStats.netRating {
                meta.append("Net \(number.oneDecimalString)")
            }
            metaLabel.text = meta.joined(separator: " · ")

        }
    }

    private func setTeamLogo() {

        if let team = currentTeam {
            teamLogo.image = team.image.Image
        }
    }

    private func setTeamSeasonStats() {

        franchiseCard.isHidden = true
        segment.isHidden = false

        var tradStats: TradStats!
        var advStats: AdvStats!

        if segment.selectedSegmentIndex == 0 {

            tradStats = (currentTeam?.currentRegularSeasonTradStats)!
            advStats = (currentTeam?.currentRegularSeasonAdvStats)!

        } else if segment.selectedSegmentIndex == 1 {

            tradStats = (currentTeam?.currentPostSeasonTradStats)!
            advStats = (currentTeam?.currentPostSeasonAdvStats)!

        }

        if !(tradStats.isEmpty) || !(advStats.isEmpty) {

            errorView.isHidden = true

            threePointPercent.set("\(tradStats.threePointPercent.threeDecimalString)")
            fieldGoalPercent.set("\(tradStats.fieldGoalPercent.threeDecimalString)")
            fieldGoalsMade.set("\(tradStats.fieldGoalPerMin.threeDecimalString)")
            threePointsMade.set("\(tradStats.threePointPerMin.oneDecimalString)")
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
            effectiveFG.set("\(advStats.effectiveFG.threeDecimalString)")
            trueShooting.set("\(advStats.trueShooting.threeDecimalString)")
            pace.set("\(advStats.pace.threeDecimalString)")
            pie.set("\(advStats.PIE.threeDecimalString)")

        } else {
            errorView.isHidden = false
        }
    }

    private func setTeamCareerStats() {

        segment.isHidden = true
        seasonCard.isHidden = true
        franchiseCard.isHidden = false

        if let team = currentTeam {

            wins.set("\(team.wins)")
            losses.set("\(team.losses)")
            winPercentage.set("\(team.winPercentage)")
            playoffApperances.set("\(team.playoffApperances)")
            divisionTitles.set("\(team.divisionTitles)")
            conferenceTitles.set("\(team.conferenceTitles)")
            leagueTitles.set("\(team.leagueTitles)")

        }
    }

}
