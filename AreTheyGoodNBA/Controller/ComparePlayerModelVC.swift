//
//  ComparePlayerModel.swift
//  AreTheyGoodNBA
//
//  Created by Seth Skocelas on 11/12/18.
//  Copyright © 2018 Seth Skocelas. All rights reserved.
//

import UIKit

class ComparePlayerModelVC: UIViewController {

    var playerOne: Player?
    var playerTwo: Player?

    var statDuration = StatDuration.CurrentSeason

    var oneModel: PlayerModel!
    var twoModel: PlayerModel!

    var responseBuilder: CompareModelResponse!

    private let backLink = BackLinkButton(label: "Back")
    private let oneAvatar = AvatarView(image: nil, initials: "?", ringColor: Theme.accent, size: 64)
    private let twoAvatar = AvatarView(image: nil, initials: "?", ringColor: Theme.link, size: 64)
    private let oneName = UILabel()
    private let twoName = UILabel()
    private let oneMeta = UILabel()
    private let twoMeta = UILabel()
    private let durationPill = PillSegmentControl(titles: ["", "Career"])
    private let verdictCard = CardView()
    private let answerLabel = UILabel()
    private let firstLineLabel = UILabel()
    private let sentencesCard = CardView()
    private let secondLineLabel = UILabel()
    private let thirdLineLabel = UILabel()
    private let statsCard = CardView()
    private let tsOne = UILabel()
    private let tsTwo = UILabel()
    private let netOne = UILabel()
    private let netTwo = UILabel()
    private let startOverButton = SecondaryButton(title: "Start over")
    private let checkStatsButton = PrimaryButton(title: "Check stats")

    override func viewDidLoad() {

        super.viewDidLoad()

        view.backgroundColor = Theme.bg
        buildLayout()

        durationPill.onSelect = { [weak self] index in self?.segmentChanged(index) }
        startOverButton.addTarget(self, action: #selector(startOverPressed), for: .touchUpInside)
        checkStatsButton.addTarget(self, action: #selector(checkStatsPressed(_:)), for: .touchUpInside)

        WebService.instance.playerGroup.notify(queue: .main) {

            self.setPlayerInfo()
            self.setClassTypeImages()

            if let playerOne = self.playerOne, let playerTwo = self.playerTwo {
                self.createModel(playerOne: playerOne, playerTwo: playerTwo)

                self.responseBuilder = CompareModelResponse(oneModel: self.oneModel, twoModel: self.twoModel)
                self.durationPill.setTitle("\(playerOne.selectedSeason)", at: 0)
                self.displayResult()

                if playerOne.modelPosition != playerTwo.modelPosition {

                    let alert = UIAlertController(title: "Comparing Two Players of Different Positions", message: "Please note that model comparisons may not be as accurate since you are comparing two players of different positions. Please review the stats for yourself to make an educated decision.", preferredStyle: .alert)

                    alert.addAction(UIAlertAction(title: "Ok", style: .default, handler: nil))

                    self.present(alert, animated: true)

                }

            }

        }

        #if DEBUG
        if CommandLine.arguments.contains("-snapshot-compteststats") {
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

        let avatarsRow = UIStackView()
        avatarsRow.distribution = .fillEqually
        avatarsRow.spacing = 20
        avatarsRow.alignment = .center
        content.addArrangedSubview(avatarsRow)

        let oneCol = UIStackView()
        oneCol.axis = .vertical
        oneCol.spacing = 4
        oneCol.alignment = .center
        avatarsRow.addArrangedSubview(oneCol)
        oneCol.addArrangedSubview(oneAvatar)

        oneName.font = Theme.title(14)
        oneName.textColor = Theme.textPrimary
        oneName.adjustsFontSizeToFitWidth = true
        oneName.minimumScaleFactor = 0.5
        oneCol.addArrangedSubview(oneName)

        oneMeta.font = Theme.caption(13)
        oneMeta.textColor = Theme.textSecondary
        oneCol.addArrangedSubview(oneMeta)

        let twoCol = UIStackView()
        twoCol.axis = .vertical
        twoCol.spacing = 4
        twoCol.alignment = .center
        avatarsRow.addArrangedSubview(twoCol)
        twoCol.addArrangedSubview(twoAvatar)

        twoName.font = Theme.title(14)
        twoName.textColor = Theme.textPrimary
        twoName.adjustsFontSizeToFitWidth = true
        twoName.minimumScaleFactor = 0.5
        twoCol.addArrangedSubview(twoName)

        twoMeta.font = Theme.caption(13)
        twoMeta.textColor = Theme.textSecondary
        twoCol.addArrangedSubview(twoMeta)

        content.addArrangedSubview(durationPill)

        verdictCard.backgroundColor = Theme.accent
        verdictCard.setPadding(24)
        content.addArrangedSubview(verdictCard)

        answerLabel.font = Theme.display(40)
        answerLabel.textColor = Theme.accentOn
        answerLabel.textAlignment = .center
        answerLabel.adjustsFontSizeToFitWidth = true
        answerLabel.minimumScaleFactor = 0.5
        verdictCard.contentStack.addArrangedSubview(answerLabel)

        firstLineLabel.font = Theme.title(16)
        firstLineLabel.textColor = Theme.accentOn
        firstLineLabel.textAlignment = .center
        firstLineLabel.numberOfLines = 0
        verdictCard.contentStack.addArrangedSubview(firstLineLabel)

        content.addArrangedSubview(sentencesCard)
        secondLineLabel.font = Theme.body(15)
        secondLineLabel.textColor = Theme.textPrimary
        secondLineLabel.numberOfLines = 0
        thirdLineLabel.font = Theme.body(15)
        thirdLineLabel.textColor = Theme.textPrimary
        thirdLineLabel.numberOfLines = 0
        sentencesCard.contentStack.addArrangedSubview(secondLineLabel)
        sentencesCard.contentStack.addArrangedSubview(thirdLineLabel)

        content.addArrangedSubview(statsCard)

        tsOne.font = Theme.title(16)
        tsOne.textColor = Theme.accent
        let tsCap = UILabel()
        tsCap.text = "True shooting"
        tsCap.font = Theme.body(14)
        tsCap.textColor = Theme.textSecondary
        tsCap.textAlignment = .center
        tsTwo.font = Theme.title(16)
        tsTwo.textColor = Theme.link
        tsTwo.textAlignment = .right
        let tsRow = UIStackView(arrangedSubviews: [tsOne, tsCap, tsTwo])
        tsRow.distribution = .fillEqually
        statsCard.contentStack.addArrangedSubview(tsRow)

        netOne.font = Theme.title(16)
        netOne.textColor = Theme.accent
        let netCap = UILabel()
        netCap.text = "Net rating"
        netCap.font = Theme.body(14)
        netCap.textColor = Theme.textSecondary
        netCap.textAlignment = .center
        netTwo.font = Theme.title(16)
        netTwo.textColor = Theme.link
        netTwo.textAlignment = .right
        let netRow = UIStackView(arrangedSubviews: [netOne, netCap, netTwo])
        netRow.distribution = .fillEqually
        statsCard.contentStack.addArrangedSubview(netRow)

        let bar = BottomActionBar(left: startOverButton, right: checkStatsButton)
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

        if let oneText = playerOne?.name, let twoText = playerTwo?.name {

            if oneText == twoText {

                oneName.text = playerOne?.seasonFullName
                twoName.text = playerTwo?.seasonFullName

            } else {

                oneName.text = oneText
                twoName.text = twoText

            }

        }

        if let one = playerOne {
            oneMeta.text = "\(one.position.prefix(1)), \(one.yearsExperience) year\(one.yearsExperience == 1 ? "" : "s")"
        }
        if let two = playerTwo {
            twoMeta.text = "\(two.position.prefix(1)), \(two.yearsExperience) year\(two.yearsExperience == 1 ? "" : "s")"
        }

    }

    func setClassTypeImages() {

        if let one = playerOne {
            oneAvatar.set(image: one.image.ImageSet ? one.image.Image : nil,
                          initials: AvatarView.initials(for: one.name))
        }

        if let two = playerTwo {
            twoAvatar.set(image: two.image.ImageSet ? two.image.Image : nil,
                          initials: AvatarView.initials(for: two.name))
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

    func segmentChanged(_ index: Int) {

        if index == 0 {
            statDuration = StatDuration.CurrentSeason
        } else if index == 1 {
            statDuration = StatDuration.Career
        }

        if let playerOne = self.playerOne, let playerTwo = self.playerTwo {
            self.createModel(playerOne: playerOne, playerTwo: playerTwo)
            self.responseBuilder = CompareModelResponse(oneModel: self.oneModel, twoModel: self.twoModel)
        }

        displayResult()

    }

    @objc func checkStatsPressed(_ sender: Any) {
        WebService.instance.playerGroup.notify(queue: .main) {
            self.performSegue(withIdentifier: "toComparePlayerStats", sender: nil)
        }
    }

    @objc func startOverPressed() {
        performSegue(withIdentifier: "toStartFromCompareModel", sender: nil)
    }

    func createModel(playerOne: Player, playerTwo: Player) {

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

    func displayResult() {

        setPlayerName()

        self.firstLineLabel.text = responseBuilder.firstLine()
        self.secondLineLabel.text = responseBuilder.secondLine()
        self.thirdLineLabel.text = responseBuilder.thirdLine()

        if let one = playerOne, let two = playerTwo {
            let oneStats = statDuration == StatDuration.CurrentSeason ? one.currentRegularSeasonAdvStats : one.careerRegularSeasonAdvStats
            let twoStats = statDuration == StatDuration.CurrentSeason ? two.currentRegularSeasonAdvStats : two.careerRegularSeasonAdvStats
            tsOne.text = oneStats.trueShooting.threeDecimalString
            tsTwo.text = twoStats.trueShooting.threeDecimalString
            netOne.text = oneStats.netRating.oneDecimalString
            netTwo.text = twoStats.netRating.oneDecimalString
        }

    }

    func setPlayerName() {

        if let one = playerOne, let two = playerTwo {

            var oneName = ""
            var twoName = ""

            if one == two && one.selectedSeason != two.selectedSeason && statDuration == StatDuration.CurrentSeason {
                oneName = one.seasonFullName
                twoName = two.seasonFullName
            } else {
                oneName = one.lastName
                twoName = two.lastName
            }

            if (self.oneModel.statsScore - self.twoModel.statsScore) >= 0.05 {
                self.answerLabel.text = "\(oneName)"
            } else if (self.oneModel.statsScore - self.twoModel.statsScore) <= -0.05 {
                self.answerLabel.text = "\(twoName)"
            } else {
                self.answerLabel.text = "\(oneName) = \(twoName)"
            }

        }

    }

}
