//
//  TeamModelVC.swift
//  AreTheyGoodNBA
//
//  Created by Seth Skocelas on 4/4/18.
//  Copyright © 2018 Seth Skocelas. All rights reserved.
//
//  UI overhaul Part 5: verdict card (semantic Yes/No color), rounded team logo,
//  numbered model-line card, restyled segment. Logic unchanged.
//

import UIKit

class TeamModelVC: UIViewController {

    var currentTeam: Team?
    var statDuration = StatDuration.CurrentSeason
    var model: TeamModel!
    var responseBuilder: TeamModelResponse!

    // UI
    private let verdictLabel = UILabel()
    private let teamLogo = UIImageView()
    private let teamNameLabel = UILabel()
    private let metaLabel = UILabel()
    private let firstModelLine = UILabel()
    private let secondModelLine = UILabel()
    private let thirdModelLine = UILabel()
    private let segment = UISegmentedControl()
    private let checkStatsButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = Theme.appBackground
        navigationController?.setNavigationBarHidden(false, animated: false)
        navigationItem.title = currentTeam?.teamName

        buildUI()

        #if DEBUG
        if CommandLine.arguments.contains("-snapshot-stats-team") {
            DispatchQueue.main.async { self.checkStatsPressed() }
        }
        #endif

        WebService.instance.teamGroup.notify(queue: .main) {

            self.setTeamInfo()
            self.setTeamLogo()

            if let team = self.currentTeam {

                self.model = TeamModel(team: team, statDuration: self.statDuration)
                self.responseBuilder = TeamModelResponse(model: self.model)
                self.segment.setTitle("\(team.selectedSeason)", forSegmentAt: 0)
                self.segment.setTitle("Overall", forSegmentAt: 1)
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

        teamLogo.contentMode = .scaleAspectFit
        teamLogo.clipsToBounds = true
        teamLogo.layer.cornerRadius = 12
        teamLogo.translatesAutoresizingMaskIntoConstraints = false
        teamLogo.widthAnchor.constraint(equalToConstant: 72).isActive = true
        teamLogo.heightAnchor.constraint(equalToConstant: 72).isActive = true

        teamNameLabel.font = Theme.Font.cardTitle
        teamNameLabel.textColor = Theme.textPrimary
        teamNameLabel.translatesAutoresizingMaskIntoConstraints = false

        metaLabel.font = Theme.Font.caption
        metaLabel.textColor = Theme.textSecondary
        metaLabel.translatesAutoresizingMaskIntoConstraints = false

        let infoCard = card()
        let infoRow = UIStackView(arrangedSubviews: [teamLogo, UIStackView(arrangedSubviews: [teamNameLabel, metaLabel])])
        infoRow.spacing = 14
        infoRow.alignment = .center
        infoRow.translatesAutoresizingMaskIntoConstraints = false
        infoCard.contentStack.addArrangedSubview(infoRow)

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

        let stack = UIStackView(arrangedSubviews: [infoCard, segment, verdictCard, modelCard, checkStatsButton])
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

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {

        if segue.identifier == "toTeamStats" {

            if let destination = segue.destination as? TeamStatsVC {

                destination.modalPresentationStyle = .fullScreen

                if let tuple = sender as? TeamStatsTuple {

                    destination.teamStatsTuple = tuple

                }

            }

        }

    }

    private func setTeamInfo() {

        if let text = currentTeam?.teamName {
            teamNameLabel.text = text
        }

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

    private func checkStatsPressed() {

        WebService.instance.teamGroup.notify(queue: .main) {
            self.performSegue(withIdentifier: "toTeamStats", sender: TeamStatsTuple(team: self.currentTeam!,statDuration: self.statDuration))
        }

    }

    @objc private func segmentChanged() {

        if segment.selectedSegmentIndex == 0 {
            statDuration = StatDuration.CurrentSeason
        } else if segment.selectedSegmentIndex == 1 {
            statDuration = StatDuration.Career
        }

        if let team = self.currentTeam {

            self.setTeamInfo()
            self.model = TeamModel(team: team, statDuration: self.statDuration)
            self.responseBuilder = TeamModelResponse(model: self.model)
            self.displayResult()
        }

    }

    private func setTeamLogo() {

        if let team = currentTeam {
            teamLogo.image = team.image.Image
        }
    }

    private func displayResult() {

        if self.model.result == Result.Yes {
            verdictLabel.text = "Yes"
            verdictLabel.textColor = Theme.verdictYes
        } else if self.model.result == Result.No {
            verdictLabel.text = "No"
            verdictLabel.textColor = Theme.verdictNo
        } else {
            verdictLabel.text = "¯\\_(ツ)_/¯"
            verdictLabel.textColor = Theme.verdictNeutral
        }

        firstModelLine.text = "1. \(responseBuilder.firstLine())"
        secondModelLine.text = "2. \(responseBuilder.secondLine())"
        thirdModelLine.text = "3. \(responseBuilder.thirdLine())"

    }

}
