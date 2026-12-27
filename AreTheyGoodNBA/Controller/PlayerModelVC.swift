//
//  PlayerModelVC.swift
//  AreTheyGoodNBA
//
//  Created by Seth Skocelas on 4/4/18.
//  Copyright © 2018 Seth Skocelas. All rights reserved.
//
//  UI overhaul Part 5: verdict card (semantic Yes/No color), circular headshot,
//  numbered model-line card, restyled segment. Logic unchanged.
//

import UIKit

class PlayerModelVC: UIViewController {

    var currentPlayer: Player?
    var statDuration = StatDuration.CurrentSeason
    var model: PlayerModel!
    var responseBuilder: PlayerModelResponse!

    // UI
    private let verdictLabel = UILabel()
    private let headshot = UIImageView()
    private let playerNameLabel = UILabel()
    private let metaLabel = UILabel()
    private let firstModelLine = UILabel()
    private let secondModelLine = UILabel()
    private let thridModelLine = UILabel()
    private let segment = UISegmentedControl()
    private let checkStatsButton = UIButton(type: .system)
    private let compareButton = UIButton(type: .system)

    override func viewDidLoad() {

        super.viewDidLoad()

        view.backgroundColor = Theme.appBackground
        navigationController?.setNavigationBarHidden(false, animated: false)
        navigationItem.title = currentPlayer?.name

        buildUI()

        #if DEBUG
        if CommandLine.arguments.contains("-snapshot-stats") {
            DispatchQueue.main.async { self.checkStatsPressed() }
        }
        if CommandLine.arguments.contains("-snapshot-comparelink") {
            DispatchQueue.main.async { self.comparePressed() }
        }
        if CommandLine.arguments.contains("-snapshot-compareentry") {
            DispatchQueue.main.async { self.comparePressed() }
        }
        #endif

        WebService.instance.playerGroup.notify(queue: .main) {

            self.setPlayerInfo()
            self.setClassTypeImage()

            if let player = self.currentPlayer {
                self.createModel(player: player)
                self.responseBuilder = PlayerModelResponse(model: self.model)
                self.segment.setTitle("\(player.selectedSeason)", forSegmentAt: 0)
                self.segment.setTitle("Career", forSegmentAt: 1)
                self.displayResult()

            }

        }
    }

    // MARK: - UI

    private func buildUI() {

        verdictLabel.font = Theme.Font.verdict
        verdictLabel.textAlignment = .center
        verdictLabel.adjustsFontForContentSizeCategory = true
        verdictLabel.translatesAutoresizingMaskIntoConstraints = false

        let verdictCard = card()
        verdictCard.contentStack.addArrangedSubview(verdictLabel)

        headshot.contentMode = .scaleAspectFill
        headshot.clipsToBounds = true
        headshot.layer.cornerRadius = 36
        headshot.translatesAutoresizingMaskIntoConstraints = false
        headshot.widthAnchor.constraint(equalToConstant: 72).isActive = true
        headshot.heightAnchor.constraint(equalToConstant: 72).isActive = true

        playerNameLabel.font = Theme.Font.cardTitle
        playerNameLabel.textColor = Theme.textPrimary
        playerNameLabel.translatesAutoresizingMaskIntoConstraints = false

        metaLabel.font = Theme.Font.caption
        metaLabel.textColor = Theme.textSecondary
        metaLabel.translatesAutoresizingMaskIntoConstraints = false

        let infoCard = card()
        let infoRow = UIStackView(arrangedSubviews: [headshot, UIStackView(arrangedSubviews: [playerNameLabel, metaLabel])])
        infoRow.spacing = 14
        infoRow.alignment = .center
        infoRow.translatesAutoresizingMaskIntoConstraints = false
        infoCard.contentStack.addArrangedSubview(infoRow)

        for line in [firstModelLine, secondModelLine, thridModelLine] {
            line.font = Theme.Font.body
            line.textColor = Theme.textPrimary
            line.numberOfLines = 0
            line.adjustsFontForContentSizeCategory = true
            line.translatesAutoresizingMaskIntoConstraints = false
        }
        let modelCard = card(title: "Why")
        modelCard.contentStack.addArrangedSubview(firstModelLine)
        modelCard.contentStack.addArrangedSubview(secondModelLine)
        modelCard.contentStack.addArrangedSubview(thridModelLine)

        segment.insertSegment(withTitle: "", at: 0, animated: false)
        segment.insertSegment(withTitle: "", at: 1, animated: false)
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

        compareButton.setTitle("Compare", for: .normal)
        compareButton.setTitleColor(Theme.accent, for: .normal)
        compareButton.titleLabel?.font = Theme.Font.body
        compareButton.translatesAutoresizingMaskIntoConstraints = false
        compareButton.addAction(UIAction { [weak self] _ in self?.comparePressed() }, for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [infoCard, segment, verdictCard, modelCard, checkStatsButton, compareButton])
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

    private func card(title: String? = nil) -> CardView {
        let card = CardView(title: title)
        card.contentStack.translatesAutoresizingMaskIntoConstraints = false
        return card
    }

    private func setPlayerInfo() {

        if let text = currentPlayer?.name {
            playerNameLabel.text = text
        }

        var meta: [String] = []
        if let text = currentPlayer?.position, !text.isEmpty { meta.append(text) }
        if let text = currentPlayer?.jerseyNumber, !text.isEmpty { meta.append("#\(text)") }
        if let number = currentPlayer?.yearsExperience { meta.append("\(number) yrs") }
        if let text = currentPlayer?.startingYear { meta.append("since \(text)") }
        metaLabel.text = meta.joined(separator: " · ")
    }

    private func setClassTypeImage() {

        if let player = currentPlayer {
            headshot.image = player.image.Image
        }
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {

        if segue.identifier == "toPlayerStats" {

            if let destination = segue.destination as? PlayerStatsVC {

                destination.modalPresentationStyle = .fullScreen

                if let tuple = sender as? PlayerStatsTuple {

                    destination.playerStatsTuple = tuple

                }

            }

        }

        if segue.identifier == "toSelectFromModel" {
            if let destination = segue.destination as? MainVC {
                    destination.modalPresentationStyle = .fullScreen
                    destination.compareMode = true
                }
            }

    }

    @objc private func segmentChanged() {

        if segment.selectedSegmentIndex == 0 {
            statDuration = StatDuration.CurrentSeason
        } else if segment.selectedSegmentIndex == 1 {
            statDuration = StatDuration.Career
        }

        if let player = self.currentPlayer {
            self.createModel(player: player)
            self.responseBuilder = PlayerModelResponse(model: self.model)
        }

        displayResult()

    }

    private func checkStatsPressed() {

        WebService.instance.playerGroup.notify(queue: .main) {
            self.performSegue(withIdentifier: "toPlayerStats", sender: PlayerStatsTuple(player: self.currentPlayer!,statDuration: self.statDuration))
        }

    }

    private func comparePressed() {

        // Hand the first player to the select screen in compare mode and pop
        // back to it; the next roster pick becomes the second player.
        if let select = navigationController?.viewControllers.first(where: { $0 is SelectVC }) as? SelectVC {
            select.comparePending = currentPlayer
            select.compareMode = true
            select.updateSelectionBanner()
        }
        navigationController?.popViewController(animated: true)
    }

    private func createModel(player: Player) {

        if player.leagueName == LeagueName.WNBA
        {
            if player.modelPosition == Position.Guard {
                self.model = WNBAGuardModel(player: player, statDuration: self.statDuration, isSecondary: false)
            } else if player.modelPosition == Position.GuardForward {
                self.model = WNBAGuardForwardModel(player: player, statDuration: self.statDuration, isSecondary: false)
            } else if player.modelPosition == Position.Forward {
                self.model = WNBAForwardModel(player: player, statDuration: self.statDuration, isSecondary: false)
            } else if player.modelPosition == Position.ForwardCenter {
                self.model = WNBAForwardCenterModel(player: player, statDuration: self.statDuration, isSecondary: false)
            } else if player.modelPosition == Position.Center {
                self.model = WNBACenterModel(player: player, statDuration: self.statDuration, isSecondary: false)
            }
        }
        else
        {
            if player.modelPosition == Position.Guard {
                self.model = GuardModel(player: player, statDuration: self.statDuration, isSecondary: false)
            } else if player.modelPosition == Position.GuardForward {
                self.model = GuardForwardModel(player: player, statDuration: self.statDuration, isSecondary: false)
            } else if player.modelPosition == Position.Forward {
                self.model = ForwardModel(player: player, statDuration: self.statDuration, isSecondary: false)
            } else if player.modelPosition == Position.ForwardCenter {
                self.model = ForwardCenterModel(player: player, statDuration: self.statDuration, isSecondary: false)
            } else if player.modelPosition == Position.Center {
                self.model = CenterModel(player: player, statDuration: self.statDuration, isSecondary: false)
            }
        }
    }

    private func displayResult() {

        if self.model.finalResult == Result.Yes {
            verdictLabel.text = "Yes"
            verdictLabel.textColor = Theme.verdictYes
        } else if self.model.finalResult == Result.No {
            verdictLabel.text = "No"
            verdictLabel.textColor = Theme.verdictNo
        } else {
            verdictLabel.text = "¯\\_(ツ)_/¯"
            verdictLabel.textColor = Theme.verdictNeutral
        }

        firstModelLine.text = "1. \(responseBuilder.firstLine())"
        secondModelLine.text = "2. \(responseBuilder.secondLine())"
        thridModelLine.text = "3. \(responseBuilder.thirdLine())"

    }
}
