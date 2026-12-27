//
//  ComparePlayerModel.swift
//  AreTheyGoodNBA
//
//  Created by Seth Skocelas on 11/12/18.
//  Copyright © 2018 Seth Skocelas. All rights reserved.
//
//  UI overhaul Part 5: verdict card ("A > B"), circular headshots, numbered
//  model-line card, restyled segment. Logic unchanged.
//

import UIKit

class ComparePlayerModelVC: UIViewController {

    var playerOne: Player?
    var playerTwo: Player?

    var statDuration = StatDuration.CurrentSeason

    var oneModel: PlayerModel!
    var twoModel: PlayerModel!

    var responseBuilder: CompareModelResponse!

    // UI
    private let verdictLabel = UILabel()
    private let playerOneImage = UIImageView()
    private let playerOneName = UILabel()
    private let oneMeta = UILabel()
    private let playerTwoImage = UIImageView()
    private let playerTwoName = UILabel()
    private let twoMeta = UILabel()
    private let firstModelLine = UILabel()
    private let secondModelLine = UILabel()
    private let thirdModelLine = UILabel()
    private let segment = UISegmentedControl()
    private let checkStatsButton = UIButton(type: .system)
    private let startOverButton = UIButton(type: .system)

    override func viewDidLoad() {

        super.viewDidLoad()

        // The Compare scene stays full in the storyboard (Interface Builder fails to
        // unarchive an emptied one); drop its stale subviews before building our own.
        view.subviews.forEach { $0.removeFromSuperview() }

        view.backgroundColor = Theme.appBackground
        navigationController?.setNavigationBarHidden(false, animated: false)
        navigationItem.title = "Compare"

        buildUI()

        #if DEBUG
        if CommandLine.arguments.contains("-snapshot-stats-compare") {
            DispatchQueue.main.async { self.checkStatsPressed() }
        }
        #endif

        WebService.instance.playerGroup.notify(queue: .main) {

            self.setPlayerInfo()
            self.setClassTypeImages()

            if let playerOne = self.playerOne, let playerTwo = self.playerTwo,
               playerOne.currentRegularSeasonTradStats != nil, playerTwo.currentRegularSeasonTradStats != nil {
                self.createModel(playerOne: playerOne, playerTwo: playerTwo)

                guard self.oneModel != nil, self.twoModel != nil else { return }

                self.responseBuilder = CompareModelResponse(oneModel: self.oneModel, twoModel: self.twoModel)
                self.displayResult()

                if playerOne.modelPosition != playerTwo.modelPosition {

                    let alert = UIAlertController(title: "Comparing Two Players of Different Positions", message: "Please note that model comparisons may not be as accurate since you are comparing two players of different positions. Please review the stats for yourself to make an educated decision.", preferredStyle: .alert)

                    alert.addAction(UIAlertAction(title: "Ok", style: .default, handler: nil))

                    self.present(alert, animated: true)

                }

            }

        }

    }

    // MARK: - UI

    private func buildUI() {

        verdictLabel.font = Theme.Font.verdict
        verdictLabel.textAlignment = .center
        verdictLabel.textColor = Theme.accent
        verdictLabel.adjustsFontForContentSizeCategory = true
        verdictLabel.translatesAutoresizingMaskIntoConstraints = false

        let verdictCard = card()
        verdictCard.contentStack.addArrangedSubview(verdictLabel)

        let oneCard = playerCard(image: playerOneImage, name: playerOneName, meta: oneMeta)
        let twoCard = playerCard(image: playerTwoImage, name: playerTwoName, meta: twoMeta)

        for line in [firstModelLine, secondModelLine, thirdModelLine] {
            line.font = Theme.Font.body
            line.textColor = Theme.textPrimary
            line.numberOfLines = 0
            line.adjustsFontForContentSizeCategory = true
            line.translatesAutoresizingMaskIntoConstraints = false
        }
        let modelCard = card(title: "Why")
        modelCard.contentStack.addArrangedSubview(firstModelLine)
        modelCard.contentStack.addArrangedSubview(secondModelLine)
        modelCard.contentStack.addArrangedSubview(thirdModelLine)

        segment.insertSegment(withTitle: "Selected Seasons", at: 0, animated: false)
        segment.insertSegment(withTitle: "Career", at: 1, animated: false)
        segment.selectedSegmentIndex = 0
        segment.addTarget(self, action: #selector(segmentChanged), for: .valueChanged)
        segment.translatesAutoresizingMaskIntoConstraints = false

        checkStatsButton.setTitle("Check Stats", for: .normal)
        checkStatsButton.setTitleColor(.white, for: .normal)
        checkStatsButton.titleLabel?.font = Theme.Font.body
        checkStatsButton.backgroundColor = Theme.accent
        checkStatsButton.layer.cornerRadius = 12
        checkStatsButton.translatesAutoresizingMaskIntoConstraints = false
        checkStatsButton.addAction(UIAction { [weak self] _ in self?.checkStatsPressed() }, for: .touchUpInside)

        startOverButton.setTitle("Start Over", for: .normal)
        startOverButton.setTitleColor(Theme.accent, for: .normal)
        startOverButton.titleLabel?.font = Theme.Font.body
        startOverButton.translatesAutoresizingMaskIntoConstraints = false
        startOverButton.addAction(UIAction { [weak self] _ in self?.startOverPressed() }, for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [oneCard, twoCard, segment, verdictCard, modelCard, checkStatsButton, startOverButton])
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

    private func playerCard(image: UIImageView, name: UILabel, meta: UILabel) -> CardView {
        image.contentMode = .scaleAspectFill
        image.clipsToBounds = true
        image.layer.cornerRadius = 28
        image.translatesAutoresizingMaskIntoConstraints = false
        image.widthAnchor.constraint(equalToConstant: 56).isActive = true
        image.heightAnchor.constraint(equalToConstant: 56).isActive = true

        name.font = Theme.Font.cardTitle
        name.textColor = Theme.textPrimary
        name.translatesAutoresizingMaskIntoConstraints = false

        meta.font = Theme.Font.caption
        meta.textColor = Theme.textSecondary
        meta.translatesAutoresizingMaskIntoConstraints = false

        let card = card()
        let row = UIStackView(arrangedSubviews: [image, UIStackView(arrangedSubviews: [name, meta])])
        row.spacing = 12
        row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false
        card.contentStack.addArrangedSubview(row)
        return card
    }

    private func card(title: String? = nil) -> CardView {
        let card = CardView(title: title)
        card.contentStack.translatesAutoresizingMaskIntoConstraints = false
        return card
    }

    private func setPlayerInfo() {

        if let oneText = playerOne?.name, let twoText = playerTwo?.name {

            if oneText == twoText {

                playerOneName.text = playerOne?.seasonFullName
                playerTwoName.text = playerTwo?.seasonFullName

            } else {
                playerOneName.text = oneText
                playerTwoName.text = twoText
            }

        }

        var oneMetaText: [String] = []
        if let text = playerOne?.selectedSeason { oneMetaText.append(text) }
        if let number = playerOne?.yearsExperience { oneMetaText.append("\(number) yrs") }
        if let text = playerOne?.position, !text.isEmpty { oneMetaText.append(text) }
        oneMeta.text = oneMetaText.joined(separator: " · ")

        var twoMetaText: [String] = []
        if let text = playerTwo?.selectedSeason { twoMetaText.append(text) }
        if let number = playerTwo?.yearsExperience { twoMetaText.append("\(number) yrs") }
        if let text = playerTwo?.position, !text.isEmpty { twoMetaText.append(text) }
        twoMeta.text = twoMetaText.joined(separator: " · ")
    }

    private func setClassTypeImages() {

        if let one = playerOne {
            playerOneImage.image = one.image.Image
        }

        if let two = playerTwo {
            playerTwoImage.image = two.image.Image
        }

    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {

        if segue.identifier == "toComparePlayerStats" {

            if let destination = segue.destination as? ComparePlayerStatsVC {
                destination.modalPresentationStyle = .fullScreen

                destination.playerOne = playerOne
                destination.playerTwo = playerTwo
                destination.statDuration = statDuration

            }

        }

        if segue.identifier == "toStartFromCompareModel" {

            if let destination = segue.destination as? MainVC {
                destination.modalPresentationStyle = .fullScreen
                destination.comparePlayer = nil
                destination.currentLeague = LeagueName.NBA
            }

        }

    }

    @objc private func segmentChanged() {

        if segment.selectedSegmentIndex == 0 {
            statDuration = StatDuration.CurrentSeason
        } else if segment.selectedSegmentIndex == 1 {
            statDuration = StatDuration.Career
        }

        if let playerOne = self.playerOne, let playerTwo = self.playerTwo {
            self.createModel(playerOne: playerOne, playerTwo: playerTwo)
            guard self.oneModel != nil, self.twoModel != nil else { return }
            self.responseBuilder = CompareModelResponse(oneModel: self.oneModel, twoModel: self.twoModel)
        }

        displayResult()

    }

    private func checkStatsPressed() {

        WebService.instance.playerGroup.notify(queue: .main) {
            self.performSegue(withIdentifier: "toComparePlayerStats", sender: nil)
        }

    }

    private func startOverPressed() {
        performSegue(withIdentifier: "toStartFromCompareModel", sender: nil)
    }

    private func createModel(playerOne: Player, playerTwo: Player) {

        if playerOne.modelPosition == Position.Guard {
            self.oneModel = GuardModel(player: playerOne, statDuration: self.statDuration, isSecondary: false)
        } else if playerOne.modelPosition == Position.GuardForward {
            self.oneModel = GuardForwardModel(player: playerOne, statDuration: self.statDuration, isSecondary: false)
        } else if playerOne.modelPosition == Position.Forward {
            self.oneModel = ForwardModel(player: playerOne, statDuration: self.statDuration, isSecondary: false)
        } else if playerOne.modelPosition == Position.ForwardCenter {
            self.oneModel = ForwardCenterModel(player: playerOne, statDuration: self.statDuration, isSecondary: false)
        } else if playerOne.modelPosition == Position.Center {
            self.oneModel = CenterModel(player: playerOne, statDuration: self.statDuration, isSecondary: false)
        }

        if playerTwo.modelPosition == Position.Guard {
            self.twoModel = GuardModel(player: playerTwo, statDuration: self.statDuration, isSecondary: false)
        } else if playerTwo.modelPosition == Position.GuardForward {
            self.twoModel = GuardForwardModel(player: playerTwo, statDuration: self.statDuration, isSecondary: false)
        } else if playerTwo.modelPosition == Position.Forward {
            self.twoModel = ForwardModel(player: playerTwo, statDuration: self.statDuration, isSecondary: false)
        } else if playerTwo.modelPosition == Position.ForwardCenter {
            self.twoModel = ForwardCenterModel(player: playerTwo, statDuration: self.statDuration, isSecondary: false)
        } else if playerTwo.modelPosition == Position.Center {
            self.twoModel = CenterModel(player: playerTwo, statDuration: self.statDuration, isSecondary: false)
        }

    }

    private func displayResult() {

        guard oneModel != nil, twoModel != nil, responseBuilder != nil else { return }

        setPlayerName()

        firstModelLine.text = "1. \(responseBuilder!.firstLine())"
        secondModelLine.text = "2. \(responseBuilder!.secondLine())"
        thirdModelLine.text = "3. \(responseBuilder!.thirdLine())"

    }

    private func setPlayerName() {

        if let one = playerOne, let two = playerTwo, let oneModel = oneModel, let twoModel = twoModel {

            var oneName = ""
            var twoName = ""

            if one == two && one.selectedSeason != two.selectedSeason && statDuration == StatDuration.CurrentSeason {
                oneName = one.seasonFullName
                twoName = two.seasonFullName
            } else {
                oneName = one.name
                twoName = two.name
            }

            if (oneModel.statsScore - twoModel.statsScore) >= 0.05 {
                self.verdictLabel.text = "\(oneName) > \(twoName)"
            } else if (oneModel.statsScore - twoModel.statsScore) <= -0.05 {
                self.verdictLabel.text = "\(twoName) > \(oneName)"
            } else {
                self.verdictLabel.text = "\(oneName) = \(twoName)"
            }

        }

    }

}
