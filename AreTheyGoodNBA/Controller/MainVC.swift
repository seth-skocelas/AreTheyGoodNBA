//
//  MainVC.swift
//  AreTheyGoodNBA
//
//  Created by Seth Skocelas on 8/17/18.
//  Copyright © 2018 Seth Skocelas. All rights reserved.
//

import UIKit

class MainVC: UIViewController {

    var selectedSeason = SEASON_YEAR_CURRENT
    var comparePlayer: Player?
    var currentSeasonArray = seasonSelectArray
    var currentLeague = WebService.instance.currentLeague

    private let appInfoButton = UIButton(type: .system)
    private let headlineLabel = UILabel()
    private let helperLabel = UILabel()
    private let leaguePill = PillSegmentControl(titles: leagueSelectArray)
    private let seasonLabel = UILabel()
    private let seasonCard = CardView()
    private let seasonTable = UITableView()
    private let actionButton = PrimaryButton(title: "Choose a player")

    override func viewDidLoad() {

        super.viewDidLoad()

        view.backgroundColor = Theme.bg
        buildLayout()

        leaguePill.onSelect = { [weak self] index in self?.leagueSelected(index) }

        seasonTable.dataSource = self
        seasonTable.delegate = self
        seasonTable.register(CheckRow.self, forCellReuseIdentifier: CheckRow.id)

        if let player = comparePlayer {

            headlineLabel.text = "Compare \(player.name) to:"
            actionButton.setTitle("Back", for: .normal)

            if player.leagueName == LeagueName.WNBA {
                leaguePill.select(1)
            } else {
                leaguePill.select(0)
            }

            leaguePill.isUserInteractionEnabled = false
            leaguePill.alpha = 0.5

        }

        #if DEBUG
        if CommandLine.arguments.contains("-snapshot-compareverdict") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { self.selectPressed(self) }
        }
        #endif

    }

    private func buildLayout() {

        appInfoButton.setTitle("App info", for: .normal)
        appInfoButton.setTitleColor(Theme.link, for: .normal)
        appInfoButton.titleLabel?.font = Theme.button(15)
        appInfoButton.addTarget(self, action: #selector(appInfoPressed), for: .touchUpInside)
        appInfoButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(appInfoButton)

        headlineLabel.text = "Are they good?"
        headlineLabel.font = Theme.display(48)
        headlineLabel.textColor = Theme.textPrimary
        headlineLabel.numberOfLines = 1
        headlineLabel.adjustsFontSizeToFitWidth = true
        headlineLabel.minimumScaleFactor = 0.5
        headlineLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(headlineLabel)

        helperLabel.text = "Pick a league and season to get a straight answer."
        helperLabel.font = Theme.body(15)
        helperLabel.textColor = Theme.textSecondary
        helperLabel.numberOfLines = 0
        helperLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(helperLabel)

        leaguePill.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(leaguePill)

        seasonLabel.text = "Season"
        seasonLabel.font = Theme.title(17)
        seasonLabel.textColor = Theme.textPrimary
        seasonLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(seasonLabel)

        seasonCard.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(seasonCard)

        seasonTable.backgroundColor = .clear
        seasonTable.separatorStyle = .none
        seasonTable.translatesAutoresizingMaskIntoConstraints = false
        seasonCard.contentStack.addArrangedSubview(seasonTable)
        seasonTable.heightAnchor.constraint(equalToConstant: 330).isActive = true

        actionButton.addTarget(self, action: #selector(actionPressed), for: .touchUpInside)
        view.addSubview(actionButton)

        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            appInfoButton.topAnchor.constraint(equalTo: guide.topAnchor, constant: 8),
            appInfoButton.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -4),

            headlineLabel.topAnchor.constraint(equalTo: appInfoButton.bottomAnchor, constant: 16),
            headlineLabel.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: Theme.margin),
            headlineLabel.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -Theme.margin),

            helperLabel.topAnchor.constraint(equalTo: headlineLabel.bottomAnchor, constant: 8),
            helperLabel.leadingAnchor.constraint(equalTo: headlineLabel.leadingAnchor),
            helperLabel.trailingAnchor.constraint(equalTo: headlineLabel.trailingAnchor),

            leaguePill.topAnchor.constraint(equalTo: helperLabel.bottomAnchor, constant: 20),
            leaguePill.leadingAnchor.constraint(equalTo: headlineLabel.leadingAnchor),
            leaguePill.trailingAnchor.constraint(equalTo: headlineLabel.trailingAnchor),

            seasonLabel.topAnchor.constraint(equalTo: leaguePill.bottomAnchor, constant: 20),
            seasonLabel.leadingAnchor.constraint(equalTo: headlineLabel.leadingAnchor),

            seasonCard.topAnchor.constraint(equalTo: seasonLabel.bottomAnchor, constant: 10),
            seasonCard.leadingAnchor.constraint(equalTo: headlineLabel.leadingAnchor),
            seasonCard.trailingAnchor.constraint(equalTo: headlineLabel.trailingAnchor),

            actionButton.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: Theme.margin),
            actionButton.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -Theme.margin),
            actionButton.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -12),
            seasonCard.bottomAnchor.constraint(equalTo: actionButton.topAnchor, constant: -16),
        ])
    }

    @objc private func appInfoPressed() {
        performSegue(withIdentifier: "toAppInfo", sender: nil)
    }

    @objc private func actionPressed() {
        if comparePlayer != nil {
            dismiss(animated: true, completion: nil)
        } else {
            selectPressed(self)
        }
    }

    func leagueSelected(_ row: Int) {

        if row == 0 {
            WebService.instance.SELECTED_LEAGUE = "LeagueID=00&"
            WebService.instance.currentLeague = LeagueName.NBA
            currentLeague = LeagueName.NBA
            WebService.instance.SELECTED_SEASON = "Season=\(seasonSelectArray[0])&"
            selectedSeason = seasonSelectArray[0]
            currentSeasonArray = seasonSelectArray
        }
        if row == 1 {
            WebService.instance.SELECTED_LEAGUE = "LeagueID=10&"
            WebService.instance.currentLeague = LeagueName.WNBA
            currentLeague = LeagueName.WNBA
            WebService.instance.SELECTED_SEASON = "Season=\(seasonWNBASelectArray[0])&"
            selectedSeason = seasonWNBASelectArray[0]
            currentSeasonArray = seasonWNBASelectArray
        }

        seasonTable.reloadData()

    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {

        if segue.identifier == "toSelect" {
            if let destination = segue.destination as? SelectVC {

                destination.modalPresentationStyle = .fullScreen

                if let season = sender as? String {
                    destination.selectedSeason = season
                }

                if let player = comparePlayer {
                    destination.comparePlayer = player
                }
            }
        }


    }

    @IBAction func selectPressed(_ sender: Any) {

        performSegue(withIdentifier: "toSelect", sender: selectedSeason)

    }

}


extension MainVC: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return currentSeasonArray.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let row = tableView.dequeueReusableCell(withIdentifier: CheckRow.id, for: indexPath) as! CheckRow
        row.avatar.isHidden = true
        row.configure(name: currentSeasonArray[indexPath.row], image: nil, selected: currentSeasonArray[indexPath.row] == selectedSeason)
        return row
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectedSeason = currentSeasonArray[indexPath.row]
        WebService.instance.SELECTED_SEASON = "Season=\(selectedSeason)&"
        tableView.reloadData()
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 52
    }

}
