//
//  ComparePlayerStatsVC.swift
//  AreTheyGoodNBA
//
//  Created by Seth Skocelas on 11/12/18.
//  Copyright © 2018 Seth Skocelas. All rights reserved.
//
//  UI overhaul Part 6: two themed player stat cards, restyled segment,
//  circular headshots, per-player ErrorStateView.
//

import UIKit

class ComparePlayerStatsVC: UIViewController {

    var playerOne: Player?
    var playerTwo: Player?
    var statDuration: StatDuration?

    // UI
    private var segment: UISegmentedControl!
    private let startOverButton = UIButton(type: .system)
    private let oneError = ErrorStateView(message: "No stats available.")
    private let twoError = ErrorStateView(message: "No stats available.")

    // Player one
    private let oneHeadshot = UIImageView()
    private let oneName = UILabel()
    private let oneMeta = UILabel()
    private let oneCard = CardView()
    private let oneTrad = CardView(title: "Traditional")
    private let oneAdv = CardView(title: "Advanced")
    private var oneGamesPlayed: StatRow!
    private var oneMinutesPlayed: StatRow!
    private var oneFieldGoalPercent: StatRow!
    private var oneThreePointPercent: StatRow!
    private var oneFieldGoalsMade: StatRow!
    private var oneThreePointsMade: StatRow!
    private var onePoints: StatRow!
    private var oneRebounds: StatRow!
    private var oneAssists: StatRow!
    private var oneTurnovers: StatRow!
    private var onePlusMinusRow: StatRow!
    private var oneOffRating: StatRow!
    private var oneDefRating: StatRow!
    private var oneNetRating: StatRow!
    private var oneUsage: StatRow!
    private var oneTrueShooting: StatRow!

    // Player two
    private let twoHeadshot = UIImageView()
    private let twoName = UILabel()
    private let twoMeta = UILabel()
    private let twoCard = CardView()
    private let twoTrad = CardView(title: "Traditional")
    private let twoAdv = CardView(title: "Advanced")
    private var twoGamesPlayed: StatRow!
    private var twoMinutesPlayed: StatRow!
    private var twoFieldGoalPercent: StatRow!
    private var twoThreePointPercent: StatRow!
    private var twoFieldGoalsMade: StatRow!
    private var twoThreePointsMade: StatRow!
    private var twoPoints: StatRow!
    private var twoRebounds: StatRow!
    private var twoAssists: StatRow!
    private var twoTurnovers: StatRow!
    private var twoPlusMinusRow: StatRow!
    private var twoOffRating: StatRow!
    private var twoDefRating: StatRow!
    private var twoNetRating: StatRow!
    private var twoUsage: StatRow!
    private var twoTrueShooting: StatRow!

    override func viewDidLoad() {

        super.viewDidLoad()

        // The storyboard scene keeps its stale subviews; drop them before building ours.
        view.subviews.forEach { $0.removeFromSuperview() }

        view.backgroundColor = Theme.appBackground
        navigationController?.setNavigationBarHidden(false, animated: false)
        navigationItem.title = "Compare Stats"

        buildUI()

        WebService.instance.playerGroup.notify(queue: .main) {
            self.setPlayerInfo()
            self.setPlayerStats()
            self.setClassTypeImages()
        }
    }

    // MARK: - UI

    private func buildUI() {

        segment = StatsUI.segment(titles: ["Regular Season", "Playoffs"])
        segment.addTarget(self, action: #selector(segmentChanged), for: .valueChanged)

        oneError.isHidden = true
        twoError.isHidden = true

        buildPlayerCard(headshot: oneHeadshot, name: oneName, meta: oneMeta, info: oneCard,
                        trad: oneTrad, adv: oneAdv,
                        gp: { self.oneGamesPlayed = $0 }, min: { self.oneMinutesPlayed = $0 },
                        fg: { self.oneFieldGoalPercent = $0 }, tp: { self.oneThreePointPercent = $0 },
                        fg3m: { self.oneFieldGoalsMade = $0 }, tp3m: { self.oneThreePointsMade = $0 },
                        pts: { self.onePoints = $0 }, reb: { self.oneRebounds = $0 },
                        ast: { self.oneAssists = $0 }, to: { self.oneTurnovers = $0 },
                        pm: { self.onePlusMinusRow = $0 },
                        ortg: { self.oneOffRating = $0 }, drtg: { self.oneDefRating = $0 },
                        nrtg: { self.oneNetRating = $0 }, usg: { self.oneUsage = $0 },
                        ts: { self.oneTrueShooting = $0 })

        buildPlayerCard(headshot: twoHeadshot, name: twoName, meta: twoMeta, info: twoCard,
                        trad: twoTrad, adv: twoAdv,
                        gp: { self.twoGamesPlayed = $0 }, min: { self.twoMinutesPlayed = $0 },
                        fg: { self.twoFieldGoalPercent = $0 }, tp: { self.twoThreePointPercent = $0 },
                        fg3m: { self.twoFieldGoalsMade = $0 }, tp3m: { self.twoThreePointsMade = $0 },
                        pts: { self.twoPoints = $0 }, reb: { self.twoRebounds = $0 },
                        ast: { self.twoAssists = $0 }, to: { self.twoTurnovers = $0 },
                        pm: { self.twoPlusMinusRow = $0 },
                        ortg: { self.twoOffRating = $0 }, drtg: { self.twoDefRating = $0 },
                        nrtg: { self.twoNetRating = $0 }, usg: { self.twoUsage = $0 },
                        ts: { self.twoTrueShooting = $0 })

        startOverButton.setTitle("Start Over", for: .normal)
        startOverButton.setTitleColor(Theme.accent, for: .normal)
        startOverButton.titleLabel?.font = Theme.Font.body
        startOverButton.translatesAutoresizingMaskIntoConstraints = false
        startOverButton.addAction(UIAction { [weak self] _ in self?.startOverPressed() }, for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [segment, oneCard, oneTrad, oneAdv, oneError, twoCard, twoTrad, twoAdv, twoError, startOverButton])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false

        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(stack)
        view.addSubview(scroll)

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
        ])
    }

    private func buildPlayerCard(headshot: UIImageView, name: UILabel, meta: UILabel, info: CardView,
                                 trad: CardView, adv: CardView,
                                 gp: (StatRow) -> Void, min: (StatRow) -> Void,
                                 fg: (StatRow) -> Void, tp: (StatRow) -> Void,
                                 fg3m: (StatRow) -> Void, tp3m: (StatRow) -> Void,
                                 pts: (StatRow) -> Void, reb: (StatRow) -> Void,
                                 ast: (StatRow) -> Void, to: (StatRow) -> Void,
                                 pm: (StatRow) -> Void,
                                 ortg: (StatRow) -> Void, drtg: (StatRow) -> Void,
                                 nrtg: (StatRow) -> Void, usg: (StatRow) -> Void,
                                 ts: (StatRow) -> Void) {

        headshot.contentMode = .scaleAspectFill
        headshot.clipsToBounds = true
        headshot.layer.cornerRadius = 28
        headshot.translatesAutoresizingMaskIntoConstraints = false
        headshot.widthAnchor.constraint(equalToConstant: 56).isActive = true
        headshot.heightAnchor.constraint(equalToConstant: 56).isActive = true

        name.font = Theme.Font.cardTitle
        name.textColor = Theme.textPrimary
        meta.font = Theme.Font.caption
        meta.textColor = Theme.textSecondary

        let row = UIStackView(arrangedSubviews: [headshot, UIStackView(arrangedSubviews: [name, meta])])
        row.spacing = 12
        row.alignment = .center
        info.contentStack.addArrangedSubview(row)

        func addRow(_ card: CardView, _ title: String, _ store: (StatRow) -> Void) {
            let row = StatRow(title)
            card.contentStack.addArrangedSubview(row.stack)
            store(row)
        }
        addRow(trad, "GP", gp)
        addRow(trad, "MIN", min)
        addRow(trad, "FG%", fg)
        addRow(trad, "3P%", tp)
        addRow(trad, "FG3M", fg3m)
        addRow(trad, "3PM", tp3m)
        addRow(trad, "PTS", pts)
        addRow(trad, "REB", reb)
        addRow(trad, "AST", ast)
        addRow(trad, "TO", to)
        let pmRow = StatRow("+/-")
        pm(pmRow)
        trad.contentStack.addArrangedSubview(pmRow.stack)
        addRow(adv, "ORtg", ortg)
        addRow(adv, "DRtg", drtg)
        addRow(adv, "NRtg", nrtg)
        addRow(adv, "USG%", usg)
        addRow(adv, "TS%", ts)
    }

    private func setPlayerInfo() {

        setPlayerName()

        var oneMetaText: [String] = []
        if let number = playerOne?.yearsExperience { oneMetaText.append("\(number) yrs") }
        if let text = playerOne?.position, !text.isEmpty { oneMetaText.append(text) }
        if let text = playerOne?.selectedSeason { oneMetaText.append(text) }
        oneMeta.text = oneMetaText.joined(separator: " · ")

        var twoMetaText: [String] = []
        if let number = playerTwo?.yearsExperience { twoMetaText.append("\(number) yrs") }
        if let text = playerTwo?.position, !text.isEmpty { twoMetaText.append(text) }
        if let text = playerTwo?.selectedSeason { twoMetaText.append(text) }
        twoMeta.text = twoMetaText.joined(separator: " · ")
    }

    private func setPlayerStats() {

        var oneTradStats: TradStats!
        var oneAdvStats: AdvStats!
        var twoTradStats: TradStats!
        var twoAdvStats: AdvStats!

        if statDuration == StatDuration.CurrentSeason {

            if segment.selectedSegmentIndex == 0 {

                oneTradStats = (playerOne?.currentRegularSeasonTradStats)!
                oneAdvStats = (playerOne?.currentRegularSeasonAdvStats)!

                twoTradStats = (playerTwo?.currentRegularSeasonTradStats)!
                twoAdvStats = (playerTwo?.currentRegularSeasonAdvStats)!

            } else if segment.selectedSegmentIndex == 1 {

                oneTradStats = (playerOne?.currentPostSeasonTradStats)!
                oneAdvStats = (playerOne?.currentPostSeasonAdvStats)!

                twoTradStats = (playerTwo?.currentPostSeasonTradStats)!
                twoAdvStats = (playerTwo?.currentPostSeasonAdvStats)!

            }

        } else if statDuration == StatDuration.Career {

            if segment.selectedSegmentIndex == 0 {

                oneTradStats = (playerOne?.careerRegularSeasonTradStats)!
                oneAdvStats = (playerOne?.careerRegularSeasonAdvStats)!

                twoTradStats = (playerTwo?.careerRegularSeasonTradStats)!
                twoAdvStats = (playerTwo?.careerRegularSeasonAdvStats)!

            } else if segment.selectedSegmentIndex == 1 {

                oneTradStats = (playerOne?.careerPostSeasonTradStats)!
                oneAdvStats = (playerOne?.careerPostSeasonAdvStats)!

                twoTradStats = (playerTwo?.careerPostSeasonTradStats)!
                twoAdvStats = (playerTwo?.careerPostSeasonAdvStats)!

            }

        }

        if !(oneTradStats.isEmpty) || !(oneAdvStats.isEmpty) {

            oneError.isHidden = true

            oneGamesPlayed.set("\(oneTradStats.gamesPlayed)")
            oneMinutesPlayed.set("\(oneTradStats.minutesPlayed.oneDecimalString)")
            oneThreePointPercent.set("\(oneTradStats.threePointPercent.threeDecimalString)")
            oneFieldGoalPercent.set("\(oneTradStats.fieldGoalPercent.threeDecimalString)")
            oneFieldGoalsMade.set("\(oneTradStats.fieldGoalPerMin.threeDecimalString)")
            oneThreePointsMade.set("\(oneTradStats.threePointPerMin.oneDecimalString)")
            onePoints.set("\(oneTradStats.points.oneDecimalString)")
            oneRebounds.set("\(oneTradStats.rebounds.oneDecimalString)")
            oneAssists.set("\(oneTradStats.assists.oneDecimalString)")
            oneTurnovers.set("\(oneTradStats.turnovers.oneDecimalString)")

            if statDuration == StatDuration.CurrentSeason {
                onePlusMinusRow.stack.isHidden = false
                onePlusMinusRow.set("\(oneTradStats.plusMinus.oneDecimalString)")
            } else {
                onePlusMinusRow.stack.isHidden = true
            }

            oneOffRating.set("\(oneAdvStats.offRating.oneDecimalString)")
            oneDefRating.set("\(oneAdvStats.defRating.oneDecimalString)")
            oneNetRating.set("\(oneAdvStats.netRating.oneDecimalString)")
            oneUsage.set("\(oneAdvStats.usage.threeDecimalString)")
            oneTrueShooting.set("\(oneAdvStats.trueShooting.threeDecimalString)")

        } else {
            oneError.isHidden = false
        }

        if !(twoTradStats.isEmpty) || !(twoAdvStats.isEmpty) {

            twoError.isHidden = true

            twoGamesPlayed.set("\(twoTradStats.gamesPlayed)")
            twoMinutesPlayed.set("\(twoTradStats.minutesPlayed.oneDecimalString)")
            twoThreePointPercent.set("\(twoTradStats.threePointPercent.threeDecimalString)")
            twoFieldGoalPercent.set("\(twoTradStats.fieldGoalPercent.threeDecimalString)")
            twoFieldGoalsMade.set("\(twoTradStats.fieldGoalPerMin.threeDecimalString)")
            twoThreePointsMade.set("\(twoTradStats.threePointPerMin.oneDecimalString)")
            twoPoints.set("\(twoTradStats.points.oneDecimalString)")
            twoRebounds.set("\(twoTradStats.rebounds.oneDecimalString)")
            twoAssists.set("\(twoTradStats.assists.oneDecimalString)")
            twoTurnovers.set("\(twoTradStats.turnovers.oneDecimalString)")

            if statDuration == StatDuration.CurrentSeason {
                twoPlusMinusRow.stack.isHidden = false
                twoPlusMinusRow.set("\(twoTradStats.plusMinus.oneDecimalString)")
            } else {
                twoPlusMinusRow.stack.isHidden = true
            }

            twoOffRating.set("\(twoAdvStats.offRating.oneDecimalString)")
            twoDefRating.set("\(twoAdvStats.defRating.oneDecimalString)")
            twoNetRating.set("\(twoAdvStats.netRating.oneDecimalString)")
            twoUsage.set("\(twoAdvStats.usage.threeDecimalString)")
            twoTrueShooting.set("\(twoAdvStats.trueShooting.threeDecimalString)")

        } else {
            twoError.isHidden = false
        }

    }

    private func setPlayerName() {

        if let one = playerOne, let two = playerTwo {

            var oneNameText = ""
            var twoNameText = ""

            if one == two && one.selectedSeason != two.selectedSeason {
                oneNameText = one.seasonFullName
                twoNameText = two.seasonFullName
            } else {
                oneNameText = one.name
                twoNameText = two.name
            }

            oneName.text = oneNameText
            twoName.text = twoNameText

        }
    }

    private func setClassTypeImages() {

        if let one = playerOne {
            oneHeadshot.image = one.image.Image
        }

        if let two = playerTwo {
            twoHeadshot.image = two.image.Image
        }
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

    @objc private func segmentChanged() {

        setPlayerStats()

    }

    private func startOverPressed() {
        performSegue(withIdentifier: "toStartFromCompareStats", sender: nil)
    }

}
