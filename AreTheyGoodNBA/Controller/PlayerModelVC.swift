//
//  PlayerModelVC.swift
//  AreTheyGoodNBA
//
//  Created by Seth Skocelas on 4/4/18.
//  Copyright © 2018 Seth Skocelas. All rights reserved.
//

import UIKit

class PlayerModelVC: UIViewController {

    var currentPlayer: Player?
    var statDuration = StatDuration.CurrentSeason
    var model: PlayerModel!
    var optionalModel: PlayerModel!
    var thirdModel: PlayerModel!
    var responseBuilder: PlayerModelResponse!

    private let backLink = BackLinkButton(label: "Home")
    private let avatar = AvatarView(image: nil, initials: "?", size: 64)
    private let nameLabel = UILabel()
    private let metaLabel = UILabel()
    private let durationPill = PillSegmentControl(titles: ["", "Career"])
    private let verdictCard = CardView()
    private let answerLabel = UILabel()
    private let firstLineLabel = UILabel()
    private let inconclusiveLabel = UILabel()
    private let strengthsCard = CardView()
    private let strengthCaption = UILabel()
    private let strengthStat = UILabel()
    private let strengthRank = UILabel()
    private let weaknessCaption = UILabel()
    private let weaknessStat = UILabel()
    private let weaknessRank = UILabel()
    private let helperLabel = UILabel()
    private let compareButton = SecondaryButton(title: "Compare")
    private let checkStatsButton = PrimaryButton(title: "Check stats")

    override func viewDidLoad() {

        super.viewDidLoad()

        view.backgroundColor = Theme.bg
        buildLayout()

        durationPill.onSelect = { [weak self] index in self?.durationChanged(index) }
        compareButton.addTarget(self, action: #selector(comparePressed(_:)), for: .touchUpInside)
        checkStatsButton.addTarget(self, action: #selector(checkStatsPressed(_:)), for: .touchUpInside)

        WebService.instance.playerGroup.notify(queue: .main) {

            self.setPlayerInfo()
            self.setClassTypeImage()

            if let player = self.currentPlayer {
                self.createModel(player: player)
                self.responseBuilder = PlayerModelResponse(model: self.model)
                self.durationPill.setTitle("\(player.selectedSeason)", at: 0)
                self.displayResult()

            }

        }

        #if DEBUG
        if CommandLine.arguments.contains("-snapshot-stats") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { self.checkStatsPressed(self) }
        }
        if CommandLine.arguments.contains("-snapshot-compare") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { self.comparePressed(self) }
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

        let bioRow = UIStackView()
        bioRow.spacing = 14
        bioRow.alignment = .center
        content.addArrangedSubview(bioRow)
        bioRow.addArrangedSubview(avatar)

        let bioText = UIStackView()
        bioText.axis = .vertical
        bioText.spacing = 4
        bioRow.addArrangedSubview(bioText)

        nameLabel.font = Theme.display(28)
        nameLabel.textColor = Theme.textPrimary
        nameLabel.numberOfLines = 1
        nameLabel.adjustsFontSizeToFitWidth = true
        nameLabel.minimumScaleFactor = 0.6
        bioText.addArrangedSubview(nameLabel)

        metaLabel.font = Theme.body(15)
        metaLabel.textColor = Theme.textSecondary
        metaLabel.numberOfLines = 0
        bioText.addArrangedSubview(metaLabel)

        content.addArrangedSubview(durationPill)

        verdictCard.backgroundColor = Theme.accent
        verdictCard.setPadding(24)
        content.addArrangedSubview(verdictCard)

        answerLabel.font = Theme.display(60)
        answerLabel.textColor = Theme.accentOn
        answerLabel.textAlignment = .center
        verdictCard.contentStack.addArrangedSubview(answerLabel)

        firstLineLabel.font = Theme.title(20)
        firstLineLabel.textColor = Theme.accentOn
        firstLineLabel.textAlignment = .center
        firstLineLabel.numberOfLines = 0
        verdictCard.contentStack.addArrangedSubview(firstLineLabel)

        inconclusiveLabel.font = Theme.body(14)
        inconclusiveLabel.textColor = Theme.accentOn
        inconclusiveLabel.textAlignment = .center
        inconclusiveLabel.numberOfLines = 0
        inconclusiveLabel.isHidden = true
        verdictCard.contentStack.addArrangedSubview(inconclusiveLabel)

        content.addArrangedSubview(strengthsCard)

        strengthCaption.font = Theme.caption(13)
        strengthCaption.textColor = Theme.textSecondary
        strengthStat.font = Theme.title(17)
        strengthStat.textColor = Theme.textPrimary
        strengthRank.font = Theme.body(15)
        strengthRank.textColor = Theme.textPrimary
        strengthRank.textAlignment = .right
        strengthRank.numberOfLines = 0
        strengthStat.setContentCompressionResistancePriority(.required, for: .horizontal)
        strengthRank.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        weaknessCaption.font = Theme.caption(13)
        weaknessCaption.textColor = Theme.textSecondary
        weaknessStat.font = Theme.title(17)
        weaknessStat.textColor = Theme.textPrimary
        weaknessRank.font = Theme.body(15)
        weaknessRank.textColor = Theme.textPrimary
        weaknessRank.textAlignment = .right
        weaknessRank.numberOfLines = 0
        weaknessStat.textAlignment = .right
        weaknessStat.setContentHuggingPriority(.defaultLow, for: .horizontal)
        weaknessCaption.setContentHuggingPriority(.defaultHigh, for: .horizontal)
        weaknessStat.setContentCompressionResistancePriority(.required, for: .horizontal)
        weaknessRank.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        let strengthHead = UIStackView(arrangedSubviews: [strengthCaption, strengthStat])
        strengthHead.spacing = 8
        strengthHead.alignment = .center
        let strengthRow = UIStackView(arrangedSubviews: [strengthHead, strengthRank])
        strengthRow.axis = .vertical
        strengthRow.spacing = 4
        strengthRank.textAlignment = .right
        let weaknessHead = UIStackView(arrangedSubviews: [weaknessCaption, weaknessStat])
        weaknessHead.spacing = 8
        weaknessHead.alignment = .center
        let weaknessRow = UIStackView(arrangedSubviews: [weaknessHead, weaknessRank])
        weaknessRow.axis = .vertical
        weaknessRow.spacing = 4
        weaknessRank.textAlignment = .right
        strengthsCard.contentStack.spacing = 14
        strengthsCard.contentStack.addArrangedSubview(strengthRow)
        strengthsCard.contentStack.addArrangedSubview(weaknessRow)

        helperLabel.text = "Don't believe me? Check the stats yourself."
        helperLabel.font = Theme.body(14)
        helperLabel.textColor = Theme.textSecondary
        helperLabel.textAlignment = .center
        content.addArrangedSubview(helperLabel)

        let bar = BottomActionBar(left: compareButton, right: checkStatsButton)
        view.addSubview(bar)
        bar.install(in: view)

        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            backLink.topAnchor.constraint(equalTo: guide.topAnchor, constant: 8),
            backLink.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 8),

            scroll.topAnchor.constraint(equalTo: backLink.bottomAnchor, constant: 12),
            scroll.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: Theme.margin),
            scroll.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -Theme.margin),
            scroll.bottomAnchor.constraint(equalTo: bar.topAnchor, constant: -12),

            content.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
            content.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
            content.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
            content.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor),

            bar.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: Theme.margin),
            bar.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -Theme.margin),
        ])
    }

    func setPlayerInfo() {

        if let text = currentPlayer?.name {
            nameLabel.text = text
        }

        if let player = currentPlayer {
            let years = player.yearsExperience
            let yearText = years == 1 ? "1 year played" : "\(years) years played"
            metaLabel.text = "\(player.position), #\(player.jerseyNumber). Drafted \(player.startingYear), \(yearText)"
        }

    }

    func setClassTypeImage() {

        if let player = currentPlayer {
            avatar.set(image: player.image.ImageSet ? player.image.Image : nil,
                       initials: AvatarView.initials(for: player.name))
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
                    destination.comparePlayer = currentPlayer
                }
            }

    }

    func durationChanged(_ index: Int) {

        if index == 0 {
            statDuration = StatDuration.CurrentSeason
        } else if index == 1 {
            statDuration = StatDuration.Career
        }

        if let player = self.currentPlayer {
            self.createModel(player: player)
            self.responseBuilder = PlayerModelResponse(model: self.model)
        }

        displayResult()

    }

    @objc func checkStatsPressed(_ sender: Any) {

        WebService.instance.playerGroup.notify(queue: .main) {
            self.performSegue(withIdentifier: "toPlayerStats", sender: PlayerStatsTuple(player: self.currentPlayer!,statDuration: self.statDuration))
        }

    }

    @objc func comparePressed(_ sender: Any) {

        self.performSegue(withIdentifier: "toSelectFromModel", sender: nil)

    }

    func createModel(player: Player) {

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

    func displayResult() {

        if self.model.finalResult == Result.Yes {
            self.answerLabel.text = "Yes"
        } else if self.model.finalResult == Result.No {
            self.answerLabel.text = "No"
        } else {
            self.answerLabel.text = "¯\\_(ツ)_/¯"
        }

        self.firstLineLabel.text = responseBuilder.firstLine()

        if self.model.inconclusiveData() {
            inconclusiveLabel.text = responseBuilder.secondLine()
            inconclusiveLabel.isHidden = false
            strengthsCard.isHidden = true
        } else {
            inconclusiveLabel.isHidden = true
            strengthsCard.isHidden = false
            let strength = responseBuilder.strengthRow()
            let weakness = responseBuilder.weaknessRow()
            strengthCaption.text = strength.label
            strengthStat.text = strength.stat
            strengthRank.text = strength.rank
            weaknessCaption.text = weakness.label
            weaknessStat.text = weakness.stat
            weaknessRank.text = weakness.rank
        }

    }

}
