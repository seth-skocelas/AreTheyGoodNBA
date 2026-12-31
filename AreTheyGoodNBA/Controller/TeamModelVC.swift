//
//  TeamModelVC.swift
//  AreTheyGoodNBA
//
//  Created by Seth Skocelas on 4/4/18.
//  Copyright © 2018 Seth Skocelas. All rights reserved.
//

import UIKit
import SVGKit

class TeamModelVC: UIViewController {

    var currentTeam: Team?
    var statDuration = StatDuration.CurrentSeason
    var model: TeamModel!
    var responseBuilder: TeamModelResponse!

    private let backLink = BackLinkButton(label: "Back")
    private let logo = UIImageView()
    private let teamName = UILabel()
    private let infoCard = CardView()
    private let firstInfoRow = StatRow(caption: "")
    private let secondInfoRow = StatRow(caption: "")
    private let durationPill = PillSegmentControl(titles: ["", "Overall"])
    private let verdictCard = CardView()
    private let answerLabel = UILabel()
    private let firstLineLabel = UILabel()
    private let linesCard = CardView()
    private let secondLineLabel = UILabel()
    private let thirdLineLabel = UILabel()
    private let checkStatsButton = PrimaryButton(title: "Check stats")

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = Theme.bg
        buildLayout()

        durationPill.onSelect = { [weak self] index in self?.segmentChanged(index) }
        checkStatsButton.addTarget(self, action: #selector(checkStatsPressed(_:)), for: .touchUpInside)

        WebService.instance.teamGroup.notify(queue: .main) {

            self.setTeamInfo()
            self.setTeamLogo()

            if let team = self.currentTeam {

                self.model = TeamModel(team: team, statDuration: self.statDuration)
                self.responseBuilder = TeamModelResponse(model: self.model)
                self.durationPill.setTitle("\(team.selectedSeason)", at: 0)
                self.displayResult()
            }

        }

        #if DEBUG
        if CommandLine.arguments.contains("-snapshot-teamoverall") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { self.durationPill.select(1) }
        }
        if CommandLine.arguments.contains("-snapshot-teamstats") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { self.checkStatsPressed(self) }
        }
        #endif
    }

    private func buildLayout() {

        backLink.action = { [weak self] in self?.dismiss(animated: true, completion: nil) }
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
        logo.widthAnchor.constraint(equalToConstant: 64).isActive = true
        logo.heightAnchor.constraint(equalToConstant: 64).isActive = true
        identityRow.addArrangedSubview(logo)

        teamName.font = Theme.display(28)
        teamName.textColor = Theme.textPrimary
        teamName.numberOfLines = 1
        teamName.adjustsFontSizeToFitWidth = true
        teamName.minimumScaleFactor = 0.6
        identityRow.addArrangedSubview(teamName)

        content.addArrangedSubview(durationPill)

        verdictCard.backgroundColor = Theme.accent
        verdictCard.setPadding(24)
        content.addArrangedSubview(verdictCard)

        answerLabel.font = Theme.display(44)
        answerLabel.textColor = Theme.accentOn
        answerLabel.textAlignment = .center
        verdictCard.contentStack.addArrangedSubview(answerLabel)

        firstLineLabel.font = Theme.title(16)
        firstLineLabel.textColor = Theme.accentOn
        firstLineLabel.textAlignment = .center
        firstLineLabel.numberOfLines = 0
        verdictCard.contentStack.addArrangedSubview(firstLineLabel)

        content.addArrangedSubview(infoCard)
        infoCard.contentStack.addArrangedSubview(firstInfoRow)
        infoCard.contentStack.addArrangedSubview(secondInfoRow)

        content.addArrangedSubview(linesCard)
        secondLineLabel.font = Theme.body(15)
        secondLineLabel.textColor = Theme.textPrimary
        secondLineLabel.numberOfLines = 0
        thirdLineLabel.font = Theme.body(15)
        thirdLineLabel.textColor = Theme.textPrimary
        thirdLineLabel.numberOfLines = 0
        linesCard.contentStack.addArrangedSubview(secondLineLabel)
        linesCard.contentStack.addArrangedSubview(thirdLineLabel)

        view.addSubview(checkStatsButton)

        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            backLink.topAnchor.constraint(equalTo: guide.topAnchor, constant: 8),
            backLink.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 8),

            scroll.topAnchor.constraint(equalTo: backLink.bottomAnchor, constant: 12),
            scroll.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: Theme.margin),
            scroll.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -Theme.margin),
            scroll.bottomAnchor.constraint(equalTo: checkStatsButton.topAnchor, constant: -12),

            content.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
            content.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
            content.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
            content.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor),

            checkStatsButton.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: Theme.margin),
            checkStatsButton.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -Theme.margin),
            checkStatsButton.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -12),
        ])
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

    func setTeamInfo() {

        if let text = currentTeam?.teamName {
            teamName.text = text
        }

        if statDuration == StatDuration.Career {

            if let text = currentTeam?.startYear {
                firstInfoRow.captionLabel.text = "Start Year"
                firstInfoRow.setValue(text)
            }

            if let team = currentTeam {
                secondInfoRow.captionLabel.text = "Overall Win/Loss"
                secondInfoRow.setValue("\(team.wins)-\(team.losses)")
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

    @objc func checkStatsPressed(_ sender: Any) {
        WebService.instance.teamGroup.notify(queue: .main) {
            self.performSegue(withIdentifier: "toTeamStats", sender: TeamStatsTuple(team: self.currentTeam!,statDuration: self.statDuration))
        }
    }

    func segmentChanged(_ index: Int) {

        if index == 0 {
            statDuration = StatDuration.CurrentSeason
        } else if index == 1 {
            statDuration = StatDuration.Career
        }

        if let team = self.currentTeam {

            self.setTeamInfo()
            self.model = TeamModel(team: team, statDuration: self.statDuration)
            self.responseBuilder = TeamModelResponse(model: self.model)
            self.displayResult()
        }

    }

    func setTeamLogo() {

        if let team = currentTeam {
            self.logo.image = team.image.ImageSet ? team.image.Image : nil
            self.logo.isHidden = !team.image.ImageSet
        }

    }

    func displayResult() {

        if self.model.result == Result.Yes {
            self.answerLabel.text = "Yes"
        } else if self.model.result == Result.No {
            self.answerLabel.text = "No"
        } else {
            self.answerLabel.text = "¯\\_(ツ)_/¯"
        }

        self.firstLineLabel.text = responseBuilder.firstLine()
        self.secondLineLabel.text = responseBuilder.secondLine()
        self.thirdLineLabel.text = responseBuilder.thirdLine()

    }

}
