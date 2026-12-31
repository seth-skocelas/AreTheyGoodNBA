//
//  PlayerStatsVC.swift
//  AreTheyGoodNBA
//
//  Created by Seth Skocelas on 4/1/18.
//  Copyright © 2018 Seth Skocelas. All rights reserved.
//

import UIKit

class PlayerStatsVC: UIViewController {

    var currentPlayer: Player?
    var playerStatsTuple: PlayerStatsTuple?
    var statDuration: StatDuration?

    private let backLink = BackLinkButton(label: "Verdict")
    private let avatar = AvatarView(image: nil, initials: "?", size: 48)
    private let titleLabel = UILabel()
    private let measurePill = PillSegmentControl(titles: ["Regular season", "Playoffs"])
    private let pointsCard = CardView()
    private let reboundsCard = CardView()
    private let assistsCard = CardView()
    private let pointsValue = UILabel()
    private let reboundsValue = UILabel()
    private let assistsValue = UILabel()
    private let gamesLine = UILabel()
    private let shootingCard = CardView()
    private let advancedCard = CardView()
    private let compareButton = PrimaryButton(title: "Compare")

    private var fgRows: [StatRow] = []
    private var advRows: [StatRow] = []
    private var plusMinusRow: StatRow?

    override func viewDidLoad() {

        super.viewDidLoad()

        view.backgroundColor = Theme.bg
        buildLayout()

        measurePill.onSelect = { [weak self] _ in self?.setPlayerStats() }
        compareButton.addTarget(self, action: #selector(comparePressed(_:)), for: .touchUpInside)

        currentPlayer = playerStatsTuple?.player
        statDuration = playerStatsTuple?.statDuration

        if statDuration == StatDuration.CurrentSeason {
            titleLabel.text = "\(currentPlayer?.name ?? ""), \(currentPlayer?.selectedSeason ?? "")"
        } else if statDuration == StatDuration.Career {
            titleLabel.text = "\(currentPlayer?.name ?? ""), career"
        }

        WebService.instance.playerGroup.notify(queue: .main) {
            self.setPlayerInfo()
            self.setPlayerStats()
            self.setClassTypeImage()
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

        let titleRow = UIStackView()
        titleRow.spacing = 12
        titleRow.alignment = .center
        content.addArrangedSubview(titleRow)
        titleRow.addArrangedSubview(avatar)

        titleLabel.font = Theme.display(28)
        titleLabel.textColor = Theme.textPrimary
        titleLabel.numberOfLines = 1
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.6
        titleRow.addArrangedSubview(titleLabel)

        content.addArrangedSubview(measurePill)

        let headlineRow = UIStackView()
        headlineRow.distribution = .fillEqually
        headlineRow.spacing = 10
        content.addArrangedSubview(headlineRow)

        for (card, value, caption) in [(pointsCard, pointsValue, "Points"), (reboundsCard, reboundsValue, "Rebounds"), (assistsCard, assistsValue, "Assists")] {
            value.font = Theme.display(26)
            value.textColor = Theme.textPrimary
            value.textAlignment = .center
            let cap = UILabel()
            cap.text = caption
            cap.font = Theme.caption(13)
            cap.textColor = Theme.textSecondary
            cap.textAlignment = .center
            card.contentStack.alignment = .center
            card.contentStack.addArrangedSubview(value)
            card.contentStack.addArrangedSubview(cap)
            headlineRow.addArrangedSubview(card)
        }

        gamesLine.font = Theme.body(14)
        gamesLine.textColor = Theme.textSecondary
        gamesLine.textAlignment = .center
        content.addArrangedSubview(gamesLine)

        let shootingHeader = UILabel()
        shootingHeader.text = "Shooting and ball control."
        shootingHeader.font = Theme.title(17)
        shootingHeader.textColor = Theme.textPrimary
        content.addArrangedSubview(shootingHeader)

        content.addArrangedSubview(shootingCard)

        let leftCol = UIStackView()
        leftCol.axis = .vertical
        leftCol.spacing = 10
        let rightCol = UIStackView()
        rightCol.axis = .vertical
        rightCol.spacing = 10
        let shootGrid = UIStackView(arrangedSubviews: [leftCol, rightCol])
        shootGrid.distribution = .fillEqually
        shootGrid.spacing = 16
        shootingCard.contentStack.addArrangedSubview(shootGrid)

        for caption in ["FG%", "3PT%", "FT%", "TS%"] {
            let row = StatRow(caption: caption)
            fgRows.append(row)
            leftCol.addArrangedSubview(row)
        }
        for caption in ["FGM/A", "3PM/A", "eFG%", "Turnovers"] {
            let row = StatRow(caption: caption)
            fgRows.append(row)
            rightCol.addArrangedSubview(row)
        }
        plusMinusRow = StatRow(caption: "Plus/Minus")
        plusMinusRow?.isHidden = true
        leftCol.addArrangedSubview(plusMinusRow!)

        let advancedHeader = UILabel()
        advancedHeader.text = "Advanced."
        advancedHeader.font = Theme.title(17)
        advancedHeader.textColor = Theme.textPrimary
        content.addArrangedSubview(advancedHeader)

        content.addArrangedSubview(advancedCard)

        let advLeft = UIStackView()
        advLeft.axis = .vertical
        advLeft.spacing = 10
        let advRight = UIStackView()
        advRight.axis = .vertical
        advRight.spacing = 10
        let advGrid = UIStackView(arrangedSubviews: [advLeft, advRight])
        advGrid.distribution = .fillEqually
        advGrid.spacing = 16
        advancedCard.contentStack.addArrangedSubview(advGrid)

        for caption in ["Off rtg", "Net rtg", "Pace"] {
            let row = StatRow(caption: caption)
            advRows.append(row)
            advLeft.addArrangedSubview(row)
        }
        for caption in ["Def rtg", "Usage", "PIE"] {
            let row = StatRow(caption: caption)
            advRows.append(row)
            advRight.addArrangedSubview(row)
        }

        view.addSubview(compareButton)

        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            backLink.topAnchor.constraint(equalTo: guide.topAnchor, constant: 8),
            backLink.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 8),

            scroll.topAnchor.constraint(equalTo: backLink.bottomAnchor, constant: 12),
            scroll.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: Theme.margin),
            scroll.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -Theme.margin),
            scroll.bottomAnchor.constraint(equalTo: compareButton.topAnchor, constant: -12),

            content.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
            content.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
            content.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
            content.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor),

            compareButton.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: Theme.margin),
            compareButton.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -Theme.margin),
            compareButton.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -12),
        ])
    }

    func setPlayerInfo() {

        if let player = currentPlayer {
            avatar.set(image: player.image.ImageSet ? player.image.Image : nil,
                       initials: AvatarView.initials(for: player.name))
        }

    }

    func setPlayerStats() {

        var tradStats: TradStats!
        var advStats: AdvStats!

        if statDuration == StatDuration.CurrentSeason {

            if measurePill.selectedIndex == 0 {

                tradStats = (currentPlayer?.currentRegularSeasonTradStats)!
                advStats = (currentPlayer?.currentRegularSeasonAdvStats)!

            } else if measurePill.selectedIndex == 1 {

                tradStats = (currentPlayer?.currentPostSeasonTradStats)!
                advStats = (currentPlayer?.currentPostSeasonAdvStats)!

            }

        } else if statDuration == StatDuration.Career {

            if measurePill.selectedIndex == 0 {

                tradStats = (currentPlayer?.careerRegularSeasonTradStats)!
                advStats = (currentPlayer?.careerRegularSeasonAdvStats)!

            } else if measurePill.selectedIndex == 1 {

                tradStats = (currentPlayer?.careerPostSeasonTradStats)!
                advStats = (currentPlayer?.careerPostSeasonAdvStats)!

            }

        }

        if !(tradStats.isEmpty) || !(advStats.isEmpty) {

            pointsValue.text = "\(tradStats.points.oneDecimalString)"
            reboundsValue.text = "\(tradStats.rebounds.oneDecimalString)"
            assistsValue.text = "\(tradStats.assists.oneDecimalString)"
            gamesLine.text = "\(tradStats.gamesPlayed) games, \(tradStats.minutesPlayed.oneDecimalString) minutes per game."

            fgRows[0].setValue("\(tradStats.fieldGoalPercent.threeDecimalString)")
            fgRows[1].setValue("\(tradStats.threePointPercent.threeDecimalString)")
            fgRows[2].setValue("\(tradStats.freeThrowPercent.threeDecimalString)")
            fgRows[3].setValue("\(advStats.trueShooting.threeDecimalString)")
            fgRows[4].setValue("\(tradStats.fieldGoalPerMin.oneDecimalString)/\(tradStats.fieldGoalAttempts.oneDecimalString)")
            fgRows[5].setValue("\(tradStats.threePointPerMin.oneDecimalString)/\(tradStats.threePointAttempts.oneDecimalString)")
            fgRows[6].setValue("\(advStats.effectiveFG.threeDecimalString)")
            fgRows[7].setValue("\(tradStats.turnovers.oneDecimalString)")

            if statDuration == StatDuration.CurrentSeason {
                plusMinusRow?.isHidden = false
                plusMinusRow?.setValue("\(tradStats.plusMinus.oneDecimalString)")
            } else {
                plusMinusRow?.isHidden = true
            }

            advRows[0].setValue("\(advStats.offRating.oneDecimalString)")
            advRows[1].setValue("\(advStats.netRating.oneDecimalString)")
            advRows[2].setValue("\(advStats.pace.threeDecimalString)")
            advRows[3].setValue("\(advStats.defRating.oneDecimalString)")
            advRows[4].setValue("\(advStats.usage.threeDecimalString)")
            advRows[5].setValue("\(advStats.PIE.threeDecimalString)")

        } else {

            ErrorStateView.install(in: self.view, title: "No Stats", message: "No stats available for this selection.")

        }

    }

    func setClassTypeImage() {

        if let player = currentPlayer {
            avatar.set(image: player.image.ImageSet ? player.image.Image : nil,
                       initials: AvatarView.initials(for: player.name))
        }

    }

    @objc func comparePressed(_ sender: Any) {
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
