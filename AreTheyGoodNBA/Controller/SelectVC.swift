//
//  SelectVC.swift
//  AreTheyGoodNBA
//
//  Created by Seth Skocelas on 3/7/18.
//  Copyright © 2018 Seth Skocelas. All rights reserved.
//

import UIKit

class SelectVC: UIViewController {

    var league: League!
    var selectedSeason: String?
    var selectedTeam = Team()
    var selectedPlayer = Player()
    var currentPlayerIndex = 0
    var comparePlayer: Player?
    var compareMode = false

    private let backLink = BackLinkButton(label: "Season")
    private let titleLabel = UILabel()
    private let teamNameLabel = UILabel()
    private let changeTeamButton = UIButton(type: .system)
    private let searchField = UITextField()
    private let rosterTable = UITableView()
    private let analyzeTeamButton = SecondaryButton(title: "Analyze team")
    private let analyzePlayerButton = PrimaryButton(title: "Analyze player")
    private var filteredRoster: [Player] = []
    private var lastLoadedSeason: String?

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let season = selectedSeason, season != lastLoadedSeason {
            createLeague()
        }
    }

    override func viewDidLoad() {

        super.viewDidLoad()

        view.backgroundColor = Theme.bg
        buildLayout()

        backLink.action = { [weak self] in self?.dismiss(animated: true, completion: nil) }
        changeTeamButton.addTarget(self, action: #selector(changeTeamPressed), for: .touchUpInside)
        searchField.addTarget(self, action: #selector(searchChanged), for: .editingChanged)
        searchField.addTarget(self, action: #selector(searchDone), for: .editingDidEndOnExit)

        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)

        rosterTable.dataSource = self
        rosterTable.delegate = self
        rosterTable.register(CheckRow.self, forCellReuseIdentifier: CheckRow.id)

        if let season = selectedSeason {
            titleLabel.text = "\(season) players"
        }

        createLeague()

        if let player = comparePlayer {
            changeTeamButton.isHidden = true
            compareMode = true
        }

        #if DEBUG
        let args = CommandLine.arguments
        func whenRosterReady(_ action: @escaping () -> Void, _ attempt: Int = 0) {
            if self.selectedTeam.teamRoster.count > 0 {
                action()
            } else if attempt < 12 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { whenRosterReady(action, attempt + 1) }
            }
        }
        if args.contains("-snapshot-verdict") && !args.contains(where: { $0.hasPrefix("-pick-") }) { whenRosterReady { self.analyzePlayerPressed(self) } }
        if args.contains("-snapshot-teamverdict") { whenRosterReady { self.analyzeTeamPressed(self) } }
        if args.contains("-snapshot-teamsheet") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { self.changeTeamPressed() }
        }
        if let pt = args.first(where: { $0.hasPrefix("-pickteam-") }) {
            let abbr = String(pt.dropFirst(10))
            whenRosterReady {
                if let t = self.league.teams.first(where: { $0.teamAbbreviation == abbr }) {
                    self.teamSelected(t)
                }
            }
        }
        if args.contains("-snapshot-compareverdict") { whenRosterReady { self.analyzePlayerPressed(self) } }
        if let pick = args.first(where: { $0.hasPrefix("-pick-") && !$0.hasPrefix("-pickteam-") }) {
            let name = pick.dropFirst(6).lowercased()
            func scan(_ attempt: Int) {
                if let idx = self.selectedTeam.teamRoster.firstIndex(where: { $0.name.lowercased().contains(name) }) {
                    self.selectedPlayer = self.selectedTeam.teamRoster[idx]
                    self.reloadRoster()
                    self.analyzePlayerPressed(self)
                    return
                }
                if attempt < 40 {
                    if let next = self.league.teams.first(where: { $0.teamRoster.isEmpty }) {
                        next.getTeamRoster()
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { scan(attempt + 1) }
                }
            }
            whenRosterReady {
                if let pt = args.first(where: { $0.hasPrefix("-pickteam-") }) {
                    let abbr = String(pt.dropFirst(10))
                    if let t = self.league.teams.first(where: { $0.teamAbbreviation == abbr }) {
                        self.teamSelected(t)
                    }
                }
                scan(0)
            }
        }
        #endif

    }

    private func buildLayout() {

        backLink.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backLink)

        titleLabel.font = Theme.display(30)
        titleLabel.textColor = Theme.textPrimary
        titleLabel.numberOfLines = 1
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.6
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)

        teamNameLabel.font = Theme.title(18)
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

        let bar = BottomActionBar(left: analyzeTeamButton, right: analyzePlayerButton)
        view.addSubview(bar)
        bar.install(in: view)
        analyzeTeamButton.addTarget(self, action: #selector(analyzeTeamPressed(_:)), for: .touchUpInside)
        analyzePlayerButton.addTarget(self, action: #selector(analyzePlayerPressed(_:)), for: .touchUpInside)

        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            backLink.topAnchor.constraint(equalTo: guide.topAnchor, constant: 8),
            backLink.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 8),

            titleLabel.topAnchor.constraint(equalTo: backLink.bottomAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: Theme.margin),
            titleLabel.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -Theme.margin),

            teamNameLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
            teamNameLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),

            changeTeamButton.centerYAnchor.constraint(equalTo: teamNameLabel.centerYAnchor),
            changeTeamButton.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),

            searchField.topAnchor.constraint(equalTo: teamNameLabel.bottomAnchor, constant: 14),
            searchField.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            searchField.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),

            rosterTable.topAnchor.constraint(equalTo: searchField.bottomAnchor, constant: 14),
            rosterTable.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            rosterTable.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            rosterTable.bottomAnchor.constraint(equalTo: bar.topAnchor, constant: -16),

            bar.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: Theme.margin),
            bar.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -Theme.margin),
        ])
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

    /// Mirrors the old team-picker didSelectRow side effects.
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

    /// Kicks off roster headshot downloads and reloads the list when they land.
    private func loadRosterImages() {
        for player in selectedTeam.teamRoster {
            player.setClassTypeImage()
        }
        WebService.instance.playerGroup.notify(queue: .main) {
            self.reloadRoster()
        }
    }

    @objc private func searchChanged() {
        reloadRoster()
    }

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

    func createLeague() {

        lastLoadedSeason = selectedSeason

        if let season = selectedSeason {
            league = League(selectedSeason: season)
        } else {
            league = League(selectedSeason: "")
        }

        WebService.instance.leagueGroup.notify(queue: .main) {

            if self.league.teams.count != 0 {

                self.league.adjustTeamListBySeason(seasonString: self.selectedSeason!)

                for team in self.league.teams {
                    team.setClassTypeImage()
                }

                self.teamNameLabel.text = self.league.teams[0].teamName

                self.league.loadTeamStandings()

                self.selectedTeam = self.league.teams[0]
                self.league.teams[0].getTeamRoster()
                self.analyzeTeamButton.isEnabled = true

                WebService.instance.teamGroup.notify(queue: .main) {

                    if self.selectedTeam.teamRoster.count != 0 {

                        self.reloadRoster()
                        self.analyzePlayerButton.isEnabled = true

                        self.selectedPlayer = self.selectedTeam.teamRoster[0]
                        self.loadRosterImages()

                    } else {

                        ErrorStateView.install(in: self.view, title: "Unable to Load Players", message: "Unable to proceed. Please verify that you are connected to the internet.") {
                            self.createLeague()
                        }

                    }

                }

            } else {

                ErrorStateView.install(in: self.view, title: "Unable to Load Teams", message: "Unable to proceed. Please verify that you are connected to the internet.") {
                    self.createLeague()
                }

            }
        }

    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {

        if segue.identifier == "toTeamModel" {

            if let destination = segue.destination as? TeamModelVC {

                destination.modalPresentationStyle = .fullScreen

                if let team = sender as? Team {

                    destination.currentTeam = team
                }

            }

        }

        if segue.identifier == "toPlayerModel" {

            if let destination = segue.destination as? PlayerModelVC {

                destination.modalPresentationStyle = .fullScreen

                if let player = sender as? Player {

                    destination.currentPlayer = player

                }

            }

        }

    }


    @objc func analyzeTeamPressed(_ sender: Any) {

        analyzeTeamButton.isEnabled = false
        analyzePlayerButton.isEnabled = false
        LoadingOverlay.shared.showOverlay(view: self.view)
        selectedTeam.getAllStats()
        selectedTeam.setClassTypeImage()
        WebService.instance.teamGroup.notify(queue: .main) {
            LoadingOverlay.shared.hideOverlayView()
            self.performSegue(withIdentifier: "toTeamModel", sender: self.selectedTeam)
            self.analyzeTeamButton.isEnabled = true
            self.analyzePlayerButton.isEnabled = true
        }

    }


    @objc func analyzePlayerPressed(_ sender: Any) {

        analyzePlayerButton.isEnabled = false
        analyzeTeamButton.isEnabled = false
        LoadingOverlay.shared.showOverlay(view: self.view)
        selectedPlayer.getAllStats()
        selectedPlayer.setClassTypeImage()

        WebService.instance.playerGroup.notify(queue: .main) {
            LoadingOverlay.shared.hideOverlayView()
            self.performSegue(withIdentifier: "toPlayerModel", sender: self.selectedPlayer)
            self.analyzePlayerButton.isEnabled = true
            self.analyzeTeamButton.isEnabled = true

        }

    }

}

extension SelectVC: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredRoster.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let row = tableView.dequeueReusableCell(withIdentifier: CheckRow.id, for: indexPath) as! CheckRow
        let player = filteredRoster[indexPath.row]
        row.configure(name: player.name, image: player.image.ImageSet ? player.image.Image : nil, selected: player.playerID == selectedPlayer.playerID)
        return row
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        currentPlayerIndex = indexPath.row
        if filteredRoster.count != 0 {
            selectedPlayer = filteredRoster[indexPath.row]
        }
        tableView.reloadData()
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 56
    }

}

/// Sheet list of teams with checkmark (replaces the 30-team picker wheel).
class TeamListSheet: UIViewController, UITableViewDataSource, UITableViewDelegate {

    private let teams: [Team]
    private let selected: Team
    private let onSelect: (Team) -> Void

    init(teams: [Team], selected: Team, onSelect: @escaping (Team) -> Void) {
        self.teams = teams
        self.selected = selected
        self.onSelect = onSelect
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.bg

        let table = UITableView(frame: view.bounds, style: .plain)
        table.backgroundColor = .clear
        table.separatorStyle = .none
        table.dataSource = self
        table.delegate = self
        table.register(CheckRow.self, forCellReuseIdentifier: CheckRow.id)
        table.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(table)

        WebService.instance.teamGroup.notify(queue: .main) {
            table.reloadData()
        }
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return teams.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let row = tableView.dequeueReusableCell(withIdentifier: CheckRow.id, for: indexPath) as! CheckRow
        let team = teams[indexPath.row]
        row.configure(name: team.teamName, image: team.image.ImageSet ? team.image.Image : nil, selected: team.teamID == selected.teamID)
        return row
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let team = teams[indexPath.row]
        dismiss(animated: true, completion: nil)
        onSelect(team)
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 56
    }

}
