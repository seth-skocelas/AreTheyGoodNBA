//
//  TeamStatsVC.swift
//  AreTheyGoodNBA
//
//  Created by Seth Skocelas on 4/4/18.
//  Copyright © 2018 Seth Skocelas. All rights reserved.
//

import UIKit
import SVGKit

class TeamStatsVC: UIViewController {

    var currentTeam: Team?
    var statDuration: StatDuration?
    var teamStatsTuple: TeamStatsTuple?

    private let backLink = BackLinkButton(label: "Back")
    private let logo = UIImageView()
    private let teamName = UILabel()
    private let infoCard = CardView()
    private let firstInfoRow = StatRow(caption: "")
    private let secondInfoRow = StatRow(caption: "")
    private let measurePill = PillSegmentControl(titles: ["Regular season", "Playoffs"])
    private let statsCard = CardView()
    private let franchiseCard = CardView()

    private var statRows: [StatRow] = []
    private var plusMinusRow: StatRow?
    private var franchiseRows: [StatRow] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        currentTeam = teamStatsTuple?.team
        statDuration = teamStatsTuple?.statDuration

        view.backgroundColor = Theme.bg
        buildLayout()

        measurePill.onSelect = { [weak self] _ in self?.segmentChanged() }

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

    private func buildLayout() {

        backLink.action = { [weak self] in self?.dismiss(animated: false, completion: nil) }
        backLink.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backLink)

        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        scroll.showsVerticalScrollIndicator = false
        view.addSubview(scroll)

        let content = UIStackView()
        content.axis = .vertical
        content.spacing = 16
        content.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(content)

        let identityRow = UIStackView()
        identityRow.spacing = 14
        identityRow.alignment = .center
        content.addArrangedSubview(identityRow)

        logo.contentMode = .scaleAspectFit
        logo.translatesAutoresizingMaskIntoConstraints = false
        logo.widthAnchor.constraint(equalToConstant: 56).isActive = true
        logo.heightAnchor.constraint(equalToConstant: 56).isActive = true
        identityRow.addArrangedSubview(logo)

        teamName.font = Theme.display(28)
        teamName.textColor = Theme.textPrimary
        teamName.numberOfLines = 1
        teamName.adjustsFontSizeToFitWidth = true
        teamName.minimumScaleFactor = 0.6
        identityRow.addArrangedSubview(teamName)

        content.addArrangedSubview(infoCard)
        infoCard.contentStack.addArrangedSubview(firstInfoRow)
        infoCard.contentStack.addArrangedSubview(secondInfoRow)

        content.addArrangedSubview(measurePill)

        content.addArrangedSubview(statsCard)

        let leftCol = UIStackView()
        leftCol.axis = .vertical
        leftCol.spacing = 10
        let rightCol = UIStackView()
        rightCol.axis = .vertical
        rightCol.spacing = 10
        let grid = UIStackView(arrangedSubviews: [leftCol, rightCol])
        grid.distribution = .fillEqually
        grid.spacing = 16
        statsCard.contentStack.addArrangedSubview(grid)

        for caption in ["FG%", "3PT%", "Points", "Rebounds", "Assists", "Turnovers"] {
            let row = StatRow(caption: caption)
            statRows.append(row)
            leftCol.addArrangedSubview(row)
        }
        plusMinusRow = StatRow(caption: "Plus/Minus")
        plusMinusRow?.isHidden = true
        leftCol.addArrangedSubview(plusMinusRow!)
        for caption in ["FGM/A", "3PM/A", "eFG%", "TS%", "Off rtg", "Def rtg", "Net rtg", "Pace", "PIE"] {
            let row = StatRow(caption: caption)
            statRows.append(row)
            rightCol.addArrangedSubview(row)
        }

        content.addArrangedSubview(franchiseCard)
        for caption in ["Wins", "Losses", "Win %", "Playoff Appearances", "Division Titles", "Conference Titles", "League Titles"] {
            let row = StatRow(caption: caption)
            franchiseRows.append(row)
            franchiseCard.contentStack.addArrangedSubview(row)
        }

        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            backLink.topAnchor.constraint(equalTo: guide.topAnchor, constant: 8),
            backLink.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 8),

            scroll.topAnchor.constraint(equalTo: backLink.bottomAnchor, constant: 12),
            scroll.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: Theme.margin),
            scroll.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -Theme.margin),
            scroll.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -12),

            content.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
            content.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
            content.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
            content.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor),
        ])
    }

    func setTeamInfo() {

        if let text = currentTeam?.teamName {
            teamName.text = text
        }

        if statDuration == StatDuration.Career {

            if let text = currentTeam?.startYear {
                firstInfoRow.captionLabel.text = "Start Year"
                firstInfoRow.setValue(text)
            }

            if let number = currentTeam?.gamesPlayed {
                secondInfoRow.captionLabel.text = "Games Played"
                secondInfoRow.setValue("\(number)")
            }

        } else {

            if let wins = currentTeam?.currentWins, let losses = currentTeam?.currentLosses {
                firstInfoRow.captionLabel.text = "Win/Loss"
                firstInfoRow.setValue("\(wins)-\(losses)")
            }

            if let number = currentTeam?.currentRegularSeasonAdvStats.netRating {
                secondInfoRow.captionLabel.text = "Net Rating"
                secondInfoRow.setValue(number.oneDecimalString)
            }

        }

    }

    func setTeamLogo() {

        if let team = currentTeam {
            self.logo.image = team.image.ImageSet ? team.image.Image : nil
            self.logo.isHidden = !team.image.ImageSet
        }

    }

    func segmentChanged() {
        setTeamInfo()
        setTeamSeasonStats()
    }

    func setTeamSeasonStats() {

        self.franchiseCard.isHidden = true
        self.measurePill.isHidden = false
        self.statsCard.isHidden = false

        var tradStats: TradStats!
        var advStats: AdvStats!

        if measurePill.selectedIndex == 0 {

            tradStats = (currentTeam?.currentRegularSeasonTradStats)!
            advStats = (currentTeam?.currentRegularSeasonAdvStats)!

        } else if measurePill.selectedIndex == 1 {

            tradStats = (currentTeam?.currentPostSeasonTradStats)!
            advStats = (currentTeam?.currentPostSeasonAdvStats)!

        }

        if !(tradStats.isEmpty) || !(advStats.isEmpty) {

            statRows[0].setValue("\(tradStats.fieldGoalPercent.threeDecimalString)")
            statRows[1].setValue("\(tradStats.threePointPercent.threeDecimalString)")
            statRows[2].setValue("\(tradStats.points.oneDecimalString)")
            statRows[3].setValue("\(tradStats.rebounds.oneDecimalString)")
            statRows[4].setValue("\(tradStats.assists.oneDecimalString)")
            statRows[5].setValue("\(tradStats.turnovers.oneDecimalString)")
            statRows[6].setValue("\(tradStats.fieldGoalPerMin.oneDecimalString)/\(tradStats.fieldGoalAttempts.oneDecimalString)")
            statRows[7].setValue("\(tradStats.threePointPerMin.oneDecimalString)/\(tradStats.threePointAttempts.oneDecimalString)")
            statRows[8].setValue("\(advStats.effectiveFG.threeDecimalString)")
            statRows[9].setValue("\(advStats.trueShooting.threeDecimalString)")
            statRows[10].setValue("\(advStats.offRating.oneDecimalString)")
            statRows[11].setValue("\(advStats.defRating.oneDecimalString)")
            statRows[12].setValue("\(advStats.netRating.oneDecimalString)")
            statRows[13].setValue("\(advStats.pace.threeDecimalString)")
            statRows[14].setValue("\(advStats.PIE.threeDecimalString)")

            if statDuration == StatDuration.CurrentSeason {
                plusMinusRow?.isHidden = false
                plusMinusRow?.setValue("\(tradStats.plusMinus.oneDecimalString)")
            } else {
                plusMinusRow?.isHidden = true
            }

        } else {

            self.statsCard.isHidden = true
            ErrorStateView.install(in: self.view, title: "No Stats", message: "No stats available for this selection.")

        }
    }

    func setTeamCareerStats() {

        self.measurePill.isHidden = true
        self.statsCard.isHidden = true
        self.franchiseCard.isHidden = false

        if let team = currentTeam {

            franchiseRows[0].setValue("\(team.wins)")
            franchiseRows[1].setValue("\(team.losses)")
            franchiseRows[2].setValue("\(team.winPercentage)")
            franchiseRows[3].setValue("\(team.playoffApperances)")
            franchiseRows[4].setValue("\(team.divisionTitles)")
            franchiseRows[5].setValue("\(team.conferenceTitles)")
            franchiseRows[6].setValue("\(team.leagueTitles)")

        }

    }

}
