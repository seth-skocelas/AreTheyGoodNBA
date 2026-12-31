//
//  ComparePlayerStatsVC.swift
//  AreTheyGoodNBA
//
//  Created by Seth Skocelas on 11/12/18.
//  Copyright © 2018 Seth Skocelas. All rights reserved.
//

import UIKit

class ComparePlayerStatsVC: UIViewController {

    var playerOne: Player?
    var playerTwo: Player?
    var statDuration: StatDuration?

    private let backLink = BackLinkButton(label: "Back")
    private let titleLabel = UILabel()
    private let measurePill = PillSegmentControl(titles: ["Regular season", "Playoffs"])
    private let oneHeader = UILabel()
    private let twoHeader = UILabel()
    private let tableCard = CardView()
    private let oneError = UILabel()
    private let twoError = UILabel()
    private let startOverButton = PrimaryButton(title: "Start over")

    private var rows: [(caption: String, one: UILabel, two: UILabel)] = []

    override func viewDidLoad() {

        super.viewDidLoad()

        view.backgroundColor = Theme.bg
        buildLayout()

        measurePill.onSelect = { [weak self] _ in self?.setPlayerStats() }
        startOverButton.addTarget(self, action: #selector(startOverPressed), for: .touchUpInside)

        if statDuration == StatDuration.CurrentSeason {
            titleLabel.text = "Current season, side by side"
        } else if statDuration == StatDuration.Career {
            titleLabel.text = "Career, side by side"
        }

        WebService.instance.playerGroup.notify(queue: .main) {
            self.setPlayerInfo()
            self.setPlayerStats()
        }

        #if DEBUG
        if CommandLine.arguments.contains("-snapshot-playoffs") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { self.measurePill.select(1) }
        }
        #endif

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

        titleLabel.font = Theme.display(28)
        titleLabel.textColor = Theme.textPrimary
        titleLabel.numberOfLines = 1
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.6
        content.addArrangedSubview(titleLabel)

        content.addArrangedSubview(measurePill)

        let headerRow = UIStackView()
        headerRow.distribution = .fillEqually
        oneHeader.font = Theme.title(17)
        oneHeader.textColor = Theme.accent
        oneHeader.textAlignment = .center
        oneHeader.adjustsFontSizeToFitWidth = true
        oneHeader.minimumScaleFactor = 0.5
        twoHeader.font = Theme.title(17)
        twoHeader.textColor = Theme.link
        twoHeader.textAlignment = .center
        twoHeader.adjustsFontSizeToFitWidth = true
        twoHeader.minimumScaleFactor = 0.5
        headerRow.addArrangedSubview(oneHeader)
        headerRow.addArrangedSubview(UILabel())
        headerRow.addArrangedSubview(twoHeader)
        content.addArrangedSubview(headerRow)

        content.addArrangedSubview(tableCard)

        oneError.font = Theme.body(14)
        oneError.textColor = Theme.textSecondary
        oneError.isHidden = true
        twoError.font = Theme.body(14)
        twoError.textColor = Theme.textSecondary
        twoError.isHidden = true
        tableCard.contentStack.addArrangedSubview(oneError)
        tableCard.contentStack.addArrangedSubview(twoError)

        let captions = ["Games", "Minutes", "Points", "Rebounds", "Assists", "Turnovers",
                        "FG%", "3PT%", "3PM", "TS%", "Usage%", "Off rtg", "Def rtg", "Net rtg"]
        for caption in captions {
            let one = UILabel()
            one.font = Theme.body(15)
            one.textColor = Theme.textPrimary
            let mid = UILabel()
            mid.text = caption
            mid.font = Theme.body(14)
            mid.textColor = Theme.textSecondary
            mid.textAlignment = .center
            let two = UILabel()
            two.font = Theme.body(15)
            two.textColor = Theme.textPrimary
            two.textAlignment = .right
            let row = UIStackView(arrangedSubviews: [one, mid, two])
            row.distribution = .fillEqually
            tableCard.contentStack.addArrangedSubview(row)
            rows.append((caption, one, two))
        }

        view.addSubview(startOverButton)

        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            backLink.topAnchor.constraint(equalTo: guide.topAnchor, constant: 8),
            backLink.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 8),

            scroll.topAnchor.constraint(equalTo: backLink.bottomAnchor, constant: 12),
            scroll.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: Theme.margin),
            scroll.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -Theme.margin),
            scroll.bottomAnchor.constraint(equalTo: startOverButton.topAnchor, constant: -12),

            content.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
            content.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
            content.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
            content.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor),

            startOverButton.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: Theme.margin),
            startOverButton.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -Theme.margin),
            startOverButton.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -12),
        ])
    }

    func setPlayerInfo() {

        if let one = playerOne, let two = playerTwo {
            if one == two && one.selectedSeason != two.selectedSeason {
                oneHeader.text = one.seasonFullName
                twoHeader.text = two.seasonFullName
            } else {
                oneHeader.text = one.lastName
                twoHeader.text = two.lastName
            }
        }

    }

    private func setRow(_ index: Int, one: String, two: String, oneEmpty: Bool = false, twoEmpty: Bool = false, better: Int) {
        let r = rows[index]
        r.one.text = oneEmpty ? (index == 7 ? "No stats" : "") : one
        r.two.text = twoEmpty ? (index == 7 ? "No stats" : "") : two
        r.one.font = (better == 1 && !oneEmpty) ? Theme.title(15) : Theme.body(15)
        r.two.font = (better == 2 && !twoEmpty) ? Theme.title(15) : Theme.body(15)
        r.one.textColor = oneEmpty ? Theme.textSecondary : (better == 1 ? Theme.accent : Theme.textPrimary)
        r.two.textColor = twoEmpty ? Theme.textSecondary : (better == 2 ? Theme.link : Theme.textPrimary)
    }

    func setPlayerStats() {

        var oneTradStats: TradStats!
        var oneAdvStats: AdvStats!
        var twoTradStats: TradStats!
        var twoAdvStats: AdvStats!

        if statDuration == StatDuration.CurrentSeason {

            if measurePill.selectedIndex == 0 {

                oneTradStats = (playerOne?.currentRegularSeasonTradStats)!
                oneAdvStats = (playerOne?.currentRegularSeasonAdvStats)!

                twoTradStats = (playerTwo?.currentRegularSeasonTradStats)!
                twoAdvStats = (playerTwo?.currentRegularSeasonAdvStats)!

            } else if measurePill.selectedIndex == 1 {

                oneTradStats = (playerOne?.currentPostSeasonTradStats)!
                oneAdvStats = (playerOne?.currentPostSeasonAdvStats)!

                twoTradStats = (playerTwo?.currentPostSeasonTradStats)!
                twoAdvStats = (playerTwo?.currentPostSeasonAdvStats)!

            }

        } else if statDuration == StatDuration.Career {

            if measurePill.selectedIndex == 0 {

                oneTradStats = (playerOne?.careerRegularSeasonTradStats)!
                oneAdvStats = (playerOne?.careerRegularSeasonAdvStats)!

                twoTradStats = (playerTwo?.careerRegularSeasonTradStats)!
                twoAdvStats = (playerTwo?.careerRegularSeasonAdvStats)!

            } else if measurePill.selectedIndex == 1 {

                oneTradStats = (playerOne?.careerPostSeasonTradStats)!
                oneAdvStats = (playerOne?.careerPostSeasonAdvStats)!

                twoTradStats = (playerTwo?.careerPostSeasonTradStats)!
                twoAdvStats = (playerTwo?.careerPostSeasonAdvStats)!

            }

        }

        let oneEmpty = oneTradStats.isEmpty && oneAdvStats.isEmpty
        let twoEmpty = twoTradStats.isEmpty && twoAdvStats.isEmpty
        oneError.isHidden = true
        twoError.isHidden = true

        func better(_ a: Double, _ b: Double, lowerIsBetter: Bool = false) -> Int {
            if a == b { return 0 }
            if lowerIsBetter { return a < b ? 1 : 2 }
            return a > b ? 1 : 2
        }

        setRow(0, one: "\(oneTradStats.gamesPlayed)", two: "\(twoTradStats.gamesPlayed)",
               oneEmpty: oneEmpty, twoEmpty: twoEmpty, better: oneEmpty ? 0 : (twoEmpty ? 1 : better(Double(oneTradStats.gamesPlayed), Double(twoTradStats.gamesPlayed))))
        setRow(1, one: oneTradStats.minutesPlayed.oneDecimalString, two: twoTradStats.minutesPlayed.oneDecimalString,
               oneEmpty: oneEmpty, twoEmpty: twoEmpty, better: oneEmpty ? 0 : (twoEmpty ? 1 : better(oneTradStats.minutesPlayed, twoTradStats.minutesPlayed)))
        setRow(2, one: oneTradStats.points.oneDecimalString, two: twoTradStats.points.oneDecimalString,
               oneEmpty: oneEmpty, twoEmpty: twoEmpty, better: oneEmpty ? 0 : (twoEmpty ? 1 : better(oneTradStats.points, twoTradStats.points)))
        setRow(3, one: oneTradStats.rebounds.oneDecimalString, two: twoTradStats.rebounds.oneDecimalString,
               oneEmpty: oneEmpty, twoEmpty: twoEmpty, better: oneEmpty ? 0 : (twoEmpty ? 1 : better(oneTradStats.rebounds, twoTradStats.rebounds)))
        setRow(4, one: oneTradStats.assists.oneDecimalString, two: twoTradStats.assists.oneDecimalString,
               oneEmpty: oneEmpty, twoEmpty: twoEmpty, better: oneEmpty ? 0 : (twoEmpty ? 1 : better(oneTradStats.assists, twoTradStats.assists)))
        setRow(5, one: oneTradStats.turnovers.oneDecimalString, two: twoTradStats.turnovers.oneDecimalString,
               oneEmpty: oneEmpty, twoEmpty: twoEmpty, better: oneEmpty ? 0 : (twoEmpty ? 1 : better(oneTradStats.turnovers, twoTradStats.turnovers, lowerIsBetter: true)))
        setRow(6, one: oneTradStats.fieldGoalPercent.threeDecimalString, two: twoTradStats.fieldGoalPercent.threeDecimalString,
               oneEmpty: oneEmpty, twoEmpty: twoEmpty, better: oneEmpty ? 0 : (twoEmpty ? 1 : better(oneTradStats.fieldGoalPercent, twoTradStats.fieldGoalPercent)))
        setRow(7, one: oneTradStats.threePointPercent.threeDecimalString, two: twoTradStats.threePointPercent.threeDecimalString,
               oneEmpty: oneEmpty, twoEmpty: twoEmpty, better: oneEmpty ? 0 : (twoEmpty ? 1 : better(oneTradStats.threePointPercent, twoTradStats.threePointPercent)))
        setRow(8, one: oneTradStats.threePointPerMin.oneDecimalString, two: twoTradStats.threePointPerMin.oneDecimalString,
               oneEmpty: oneEmpty, twoEmpty: twoEmpty, better: oneEmpty ? 0 : (twoEmpty ? 1 : better(oneTradStats.threePointPerMin, twoTradStats.threePointPerMin)))
        setRow(9, one: oneAdvStats.trueShooting.threeDecimalString, two: twoAdvStats.trueShooting.threeDecimalString,
               oneEmpty: oneEmpty, twoEmpty: twoEmpty, better: oneEmpty ? 0 : (twoEmpty ? 1 : better(oneAdvStats.trueShooting, twoAdvStats.trueShooting)))
        setRow(10, one: oneAdvStats.usage.threeDecimalString, two: twoAdvStats.usage.threeDecimalString, oneEmpty: oneEmpty, twoEmpty: twoEmpty, better: 0)
        setRow(11, one: oneAdvStats.offRating.oneDecimalString, two: twoAdvStats.offRating.oneDecimalString,
               oneEmpty: oneEmpty, twoEmpty: twoEmpty, better: oneEmpty ? 0 : (twoEmpty ? 1 : better(oneAdvStats.offRating, twoAdvStats.offRating)))
        setRow(12, one: oneAdvStats.defRating.oneDecimalString, two: twoAdvStats.defRating.oneDecimalString,
               oneEmpty: oneEmpty, twoEmpty: twoEmpty, better: oneEmpty ? 0 : (twoEmpty ? 1 : better(oneAdvStats.defRating, twoAdvStats.defRating, lowerIsBetter: true)))
        setRow(13, one: oneAdvStats.netRating.oneDecimalString, two: twoAdvStats.netRating.oneDecimalString,
               oneEmpty: oneEmpty, twoEmpty: twoEmpty, better: oneEmpty ? 0 : (twoEmpty ? 1 : better(oneAdvStats.netRating, twoAdvStats.netRating)))

    }

    @objc func startOverPressed() {
        performSegue(withIdentifier: "toStartFromCompareStats", sender: nil)
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {

        if segue.identifier == "toStartFromCompareStats" {

            if let destination = segue.destination as? MainVC {
                destination.modalPresentationStyle = .fullScreen
                destination.comparePlayer = nil
                destination.currentLeague = LeagueName.NBA
            }

        }

    }

}
