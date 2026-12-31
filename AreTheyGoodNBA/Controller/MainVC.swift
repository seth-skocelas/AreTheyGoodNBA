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

    private var league: League!
    private var selectedTeam = Team()
    private var selectedPlayer = Player()
    private var filteredRoster: [Player] = []

    private let appInfoButton = UIButton(type: .system)
    private let cancelButton = UIButton(type: .system)
    private let headlineLabel = UILabel()
    private let helperLabel = UILabel()
    private let leaguePill = PillSegmentControl(titles: leagueSelectArray)
    private let seasonLabel = UILabel()
    private let seasonCard = CardView()
    private let seasonTable = UITableView()
    private let teamNameLabel = UILabel()
    private let changeTeamButton = UIButton(type: .system)
    private let searchField = UITextField()
    private let rosterTable = UITableView()
    private let actionButton = PrimaryButton(title: "Choose a player")

    override func viewDidLoad() {

        super.viewDidLoad()

        view.backgroundColor = Theme.bg
        buildLayout()

        leaguePill.onSelect = { [weak self] index in self?.leagueSelected(index) }

        seasonTable.dataSource = self
        seasonTable.delegate = self
        seasonTable.register(CheckRow.self, forCellReuseIdentifier: CheckRow.id)
        rosterTable.dataSource = self
        rosterTable.delegate = self
        rosterTable.register(CheckRow.self, forCellReuseIdentifier: CheckRow.id)
        searchField.addTarget(self, action: #selector(searchChanged), for: .editingChanged)
        searchField.addTarget(self, action: #selector(searchDone), for: .editingDidEndOnExit)
        changeTeamButton.addTarget(self, action: #selector(changeTeamPressed), for: .touchUpInside)

        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)

        if let player = comparePlayer {

            headlineLabel.text = "Compare \(player.name) with"
            helperLabel.isHidden = true
            appInfoButton.isHidden = true
            cancelButton.isHidden = false
            actionButton.setTitle("Compare with \(player.lastName)", for: .normal)

            if player.leagueName == LeagueName.WNBA {
                leaguePill.select(1)
            } else {
                leaguePill.select(0)
            }

            leaguePill.isUserInteractionEnabled = false
            leaguePill.alpha = 0.5

            loadLeague()

        } else {
            cancelButton.isHidden = true
            teamNameLabel.isHidden = true
            changeTeamButton.isHidden = true
            searchField.isHidden = true
            rosterTable.isHidden = true
        }

        #if DEBUG
        if CommandLine.arguments.contains("-snapshot-wnba") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.leaguePill.select(1)
                self.selectPressed(self)
            }
        }
        if CommandLine.arguments.contains("-snapshot-compareverdict") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                if self.comparePlayer != nil { self.runCompare() } else { self.selectPressed(self) }
            }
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

        cancelButton.setTitle("Cancel", for: .normal)
        cancelButton.setTitleColor(Theme.link, for: .normal)
        cancelButton.titleLabel?.font = Theme.button(15)
        cancelButton.addTarget(self, action: #selector(cancelPressed), for: .touchUpInside)
        cancelButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(cancelButton)

        headlineLabel.text = "Are they good?"
        headlineLabel.font = Theme.display(48)
        headlineLabel.textColor = Theme.textPrimary
        headlineLabel.numberOfLines = 2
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
        seasonTable.heightAnchor.constraint(equalToConstant: comparePlayer != nil ? 104 : 200).isActive = true

        teamNameLabel.font = Theme.title(17)
        teamNameLabel.textColor = Theme.textPrimary
        teamNameLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(teamNameLabel)

        changeTeamButton.setTitle("Change team ⌄", for: .normal)
        changeTeamButton.setTitleColor(Theme.link, for: .normal)
        changeTeamButton.titleLabel?.font = Theme.button(15)
        changeTeamButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(changeTeamButton)

        searchField.placeholder = "Search players"
        searchField.textColor = Theme.textPrimary
        searchField.font = Theme.body(15)
        searchField.backgroundColor = Theme.surface
        searchField.layer.cornerRadius = 12
        searchField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 0))
        searchField.leftViewMode = .always
        searchField.translatesAutoresizingMaskIntoConstraints = false
        searchField.heightAnchor.constraint(equalToConstant: 44).isActive = true
        view.addSubview(searchField)

        rosterTable.backgroundColor = .clear
        rosterTable.separatorStyle = .none
        rosterTable.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(rosterTable)

        actionButton.addTarget(self, action: #selector(actionPressed), for: .touchUpInside)
        view.addSubview(actionButton)

        let guide = view.safeAreaLayoutGuide
        let pillTop = comparePlayer != nil
            ? leaguePill.topAnchor.constraint(equalTo: headlineLabel.bottomAnchor, constant: 8)
            : leaguePill.topAnchor.constraint(equalTo: helperLabel.bottomAnchor, constant: 20)
        NSLayoutConstraint.activate([
            appInfoButton.topAnchor.constraint(equalTo: guide.topAnchor, constant: 8),
            appInfoButton.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -4),
            cancelButton.centerYAnchor.constraint(equalTo: appInfoButton.centerYAnchor),
            cancelButton.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -4),

            headlineLabel.topAnchor.constraint(equalTo: appInfoButton.bottomAnchor, constant: 16),
            headlineLabel.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: Theme.margin),
            headlineLabel.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -Theme.margin),

            helperLabel.topAnchor.constraint(equalTo: headlineLabel.bottomAnchor, constant: 8),
            helperLabel.leadingAnchor.constraint(equalTo: headlineLabel.leadingAnchor),
            helperLabel.trailingAnchor.constraint(equalTo: headlineLabel.trailingAnchor),

            pillTop,
            leaguePill.leadingAnchor.constraint(equalTo: headlineLabel.leadingAnchor),
            leaguePill.trailingAnchor.constraint(equalTo: headlineLabel.trailingAnchor),
            seasonLabel.topAnchor.constraint(equalTo: leaguePill.bottomAnchor, constant: 20),
            seasonLabel.leadingAnchor.constraint(equalTo: headlineLabel.leadingAnchor),

            seasonCard.topAnchor.constraint(equalTo: seasonLabel.bottomAnchor, constant: 10),
            seasonCard.leadingAnchor.constraint(equalTo: headlineLabel.leadingAnchor),
            seasonCard.trailingAnchor.constraint(equalTo: headlineLabel.trailingAnchor),

            teamNameLabel.topAnchor.constraint(equalTo: seasonCard.bottomAnchor, constant: 16),
            teamNameLabel.leadingAnchor.constraint(equalTo: headlineLabel.leadingAnchor),
            changeTeamButton.centerYAnchor.constraint(equalTo: teamNameLabel.centerYAnchor),
            changeTeamButton.trailingAnchor.constraint(equalTo: headlineLabel.trailingAnchor),

            searchField.topAnchor.constraint(equalTo: teamNameLabel.bottomAnchor, constant: 14),
            searchField.leadingAnchor.constraint(equalTo: headlineLabel.leadingAnchor),
            searchField.trailingAnchor.constraint(equalTo: headlineLabel.trailingAnchor),

            rosterTable.topAnchor.constraint(equalTo: searchField.bottomAnchor, constant: 14),
            rosterTable.leadingAnchor.constraint(equalTo: headlineLabel.leadingAnchor),
            rosterTable.trailingAnchor.constraint(equalTo: headlineLabel.trailingAnchor),
            rosterTable.bottomAnchor.constraint(equalTo: actionButton.topAnchor, constant: -16),

            actionButton.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: Theme.margin),
            actionButton.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -Theme.margin),
            actionButton.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -12),
        ])
    }

    private func loadLeague() {
        league = League(selectedSeason: selectedSeason)
        WebService.instance.leagueGroup.notify(queue: .main) {
            self.league.adjustTeamListBySeason(seasonString: self.selectedSeason)
            for team in self.league.teams { team.setClassTypeImage() }
            self.selectedTeam = self.league.teams[0]
            self.teamNameLabel.text = self.selectedTeam.teamName
            self.selectedTeam.getTeamRoster()
            WebService.instance.teamGroup.notify(queue: .main) {
                if self.selectedTeam.teamRoster.count != 0 {
                    self.selectedPlayer = self.selectedTeam.teamRoster[0]
                    self.reloadRoster()
                    self.loadRosterImages()
                }
            }
        }
    }

    private func loadRosterImages() {
        for player in selectedTeam.teamRoster {
            player.setClassTypeImage()
        }
        WebService.instance.playerGroup.notify(queue: .main) {
            self.reloadRoster()
        }
    }

    @objc private func changeTeamPressed() {
        let sheet = TeamListSheet(teams: league.teams, selected: selectedTeam) { [weak self] team in
            self?.teamSelected(team)
        }
        sheet.modalPresentationStyle = .pageSheet
        if let sheet = sheet.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
        }
        present(sheet, animated: true, completion: nil)
    }

    private func teamSelected(_ team: Team) {
        selectedTeam = team
        teamNameLabel.text = team.teamName
        selectedTeam.getTeamRoster()
        WebService.instance.teamGroup.notify(queue: .main) {
            if self.selectedTeam.teamRoster.count != 0 {
                self.selectedPlayer = self.selectedTeam.teamRoster[0]
                self.reloadRoster()
                self.loadRosterImages()
            }
        }
    }

    @objc private func searchChanged() { reloadRoster() }

    @objc private func searchDone() { view.endEditing(true) }

    @objc private func dismissKeyboard() { view.endEditing(true) }

    private func reloadRoster() {
        let roster = selectedTeam.teamRoster
        if let query = searchField.text, !query.isEmpty {
            filteredRoster = roster.filter { $0.name.lowercased().contains(query.lowercased()) }
        } else {
            filteredRoster = roster
        }
        rosterTable.reloadData()
    }

    @objc private func cancelPressed() {
        dismiss(animated: true, completion: nil)
    }

    @objc private func appInfoPressed() {
        performSegue(withIdentifier: "toAppInfo", sender: nil)
    }

    @objc private func actionPressed() {
        if comparePlayer != nil {
            runCompare()
        } else {
            selectPressed(self)
        }
    }

    private func runCompare() {
        comparePlayer?.getAllStats()
        selectedPlayer.getAllStats()
        comparePlayer?.setClassTypeImage()
        selectedPlayer.setClassTypeImage()
        WebService.instance.playerGroup.notify(queue: .main) {
            self.performSegue(withIdentifier: "toComparePlayerModel", sender: nil)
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

        if segue.identifier == "toComparePlayerModel" {
            if let destination = segue.destination as? ComparePlayerModelVC {
                destination.modalPresentationStyle = .fullScreen
                destination.playerOne = comparePlayer
                destination.playerTwo = selectedPlayer
            }
        }

    }

    @IBAction func selectPressed(_ sender: Any) {

        WebService.instance.SELECTED_SEASON = "Season=\(selectedSeason)&"
        performSegue(withIdentifier: "toSelect", sender: selectedSeason)

    }

}


extension MainVC: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if tableView == seasonTable {
            return currentSeasonArray.count
        }
        return filteredRoster.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let row = tableView.dequeueReusableCell(withIdentifier: CheckRow.id, for: indexPath) as! CheckRow
        if tableView == seasonTable {
            row.avatar.isHidden = true
            row.configure(name: currentSeasonArray[indexPath.row], image: nil, selected: currentSeasonArray[indexPath.row] == selectedSeason)
        } else {
            let player = filteredRoster[indexPath.row]
            row.configure(name: player.name, image: player.image.ImageSet ? player.image.Image : nil, selected: player.playerID == selectedPlayer.playerID)
        }
        return row
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if tableView == seasonTable {
            selectedSeason = currentSeasonArray[indexPath.row]
            WebService.instance.SELECTED_SEASON = "Season=\(selectedSeason)&"
            tableView.reloadData()
        } else {
            if filteredRoster.count != 0 {
                selectedPlayer = filteredRoster[indexPath.row]
            }
            tableView.reloadData()
        }
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 52
    }

}
