//
//  SelectVC.swift
//  AreTheyGoodNBA
//
//  Created by Seth Skocelas on 3/7/18.
//  Copyright © 2018 Seth Skocelas. All rights reserved.
//
//  UI overhaul Part 4: the two stacked UIPickerViews become ONE UITableView with two
//  sections — Team (logo + name) and Roster (headshot + name + position/jersey).
//  Selection handlers mirror the old picker delegate's side effects exactly.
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
    var comparePending: Player?;

    // UI
    private let table = UITableView(frame: .zero, style: .insetGrouped)
    private let teamButton = UIButton(type: .system)
    private let playerButton = UIButton(type: .system)
    private let selectionBanner = CardView()
    private let bannerLabel = UILabel()

    override func viewDidLoad() {

        super.viewDidLoad()

        view.backgroundColor = Theme.appBackground
        navigationItem.title = selectedSeason
        navigationController?.setNavigationBarHidden(false, animated: false)

        buildUI()
        createLeague()

        if compareMode {
            teamButton.isHidden = true
        }
    }

    // MARK: - UI

    private func buildUI() {

        table.dataSource = self
        table.delegate = self
        table.register(SelectRowCell.self, forCellReuseIdentifier: SelectRowCell.reuseID)
        table.translatesAutoresizingMaskIntoConstraints = false

        configureActionButton(teamButton, title: "Analyze Team") { [weak self] in self?.analyzeTeamPressed() }
        configureActionButton(playerButton, title: "Analyze Player") { [weak self] in self?.analyzePlayerPressed() }

        let buttonRow = UIStackView(arrangedSubviews: [teamButton, playerButton])
        buttonRow.distribution = .fillEqually
        buttonRow.spacing = 16
        buttonRow.translatesAutoresizingMaskIntoConstraints = false

        bannerLabel.font = Theme.Font.caption
        bannerLabel.textColor = Theme.textSecondary
        bannerLabel.textAlignment = .center
        bannerLabel.numberOfLines = 2
        selectionBanner.contentStack.addArrangedSubview(bannerLabel)
        selectionBanner.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(table)
        view.addSubview(selectionBanner)
        view.addSubview(buttonRow)

        NSLayoutConstraint.activate([
            table.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            table.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            table.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),

            selectionBanner.leadingAnchor.constraint(equalTo: buttonRow.leadingAnchor),
            selectionBanner.trailingAnchor.constraint(equalTo: buttonRow.trailingAnchor),
            selectionBanner.bottomAnchor.constraint(equalTo: buttonRow.topAnchor, constant: -12),
            table.bottomAnchor.constraint(equalTo: selectionBanner.topAnchor, constant: -12),

            buttonRow.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 24),
            buttonRow.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -24),
            buttonRow.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            buttonRow.heightAnchor.constraint(equalToConstant: 52),
            buttonRow.topAnchor.constraint(equalTo: selectionBanner.bottomAnchor, constant: 12),
        ])

        updateSelectionBanner()
    }

    /// Keeps the chosen team + player (or compare pick) visible above the buttons.
    func updateSelectionBanner() {

        if compareMode {
            let first = comparePlayer?.name ?? comparePending?.name ?? "pick the first player"
            let second = selectedPlayer.name.isEmpty ? "pick the second player" : selectedPlayer.name
            bannerLabel.text = "Comparing \(first) vs \(second)"
        } else {
            bannerLabel.text = "\(selectedTeam.teamName) · \(selectedPlayer.name)"
        }
    }

    private func configureActionButton(_ button: UIButton, title: String, action: @escaping () -> Void) {
        button.setTitle(title, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = Theme.Font.body
        button.backgroundColor = Theme.accent
        button.layer.cornerRadius = 12
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addAction(UIAction { _ in action() }, for: .touchUpInside)
    }

    /// Kicks off roster headshot downloads and reloads once they land.
    private func loadRosterHeadshots() {
        for player in selectedTeam.teamRoster { player.setClassTypeImage() }
        WebService.instance.playerGroup.notify(queue: .main) { self.table.reloadData() }
    }

    func createLeague() {

        if let season = selectedSeason {
            league = League(selectedSeason: season)
        } else {
            league = League(selectedSeason: "")
        }

        WebService.instance.leagueGroup.notify(queue: .main) {

            if self.league.teams.count != 0 {

                self.league.adjustTeamListBySeason(seasonString: self.selectedSeason!)

                // Kick off logo downloads; the teamGroup.notify below drains with them.
                for team in self.league.teams { team.setClassTypeImage() }

                self.table.reloadData()

                self.league.loadTeamStandings()

                self.selectedTeam = self.league.teams[0]
                self.league.teams[0].getTeamRoster()
                self.teamButton.isEnabled = true

                WebService.instance.teamGroup.notify(queue: .main) {

                    if self.selectedTeam.teamRoster.count != 0 {

                        if !self.compareMode {
                            self.selectedPlayer = self.selectedTeam.teamRoster[0]
                        }
                        self.loadRosterHeadshots()
                        self.table.reloadData()
                        self.playerButton.isEnabled = true

                        self.updateSelectionBanner()

                        #if DEBUG
                        if CommandLine.arguments.contains("-snapshot-verdict") {
                            DispatchQueue.main.async { self.analyzePlayerPressed() }
                        }
                        if CommandLine.arguments.contains("-snapshot-verdict-team") {
                            DispatchQueue.main.async { self.analyzeTeamPressed() }
                        }
                        if CommandLine.arguments.contains("-snapshot-compare"),
                           self.selectedTeam.teamRoster.count > 1 {
                            DispatchQueue.main.async {
                                self.comparePlayer = self.selectedTeam.teamRoster[1]
                                self.compareMode = true
                                self.analyzePlayerPressed()
                            }
                        }
                        if CommandLine.arguments.contains("-snapshot-secondpick") {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                                self.comparePlayer = self.comparePending
                                let r2 = RosterVC()
                                r2.team = self.selectedTeam
                                r2.onSelect = { p in
                                    self.selectedPlayer = p
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("pick.txt")
                                        try? self.selectedPlayer.name.write(to: url, atomically: true, encoding: .utf8)
                                    }
                                    self.analyzePlayerPressed()
                                }
                                self.navigationController?.pushViewController(r2, animated: false)
                                r2.onSelect?(self.selectedTeam.teamRoster[3])
                            }
                        }
                        if CommandLine.arguments.contains("-snapshot-twopicks") {
                            DispatchQueue.main.async {
                                self.compareMode = true
                                self.comparePlayer = self.selectedTeam.teamRoster[0]
                                let r2 = RosterVC()
                                r2.team = self.selectedTeam
                                r2.onSelect = { p in
                                    self.selectedPlayer = p
                                    self.analyzePlayerPressed()
                                }
                                self.navigationController?.pushViewController(r2, animated: false)
                            }
                        }
                        if CommandLine.arguments.contains("-snapshot-compare2") {
                            DispatchQueue.main.async {
                                self.comparePlayer = self.selectedTeam.teamRoster[0]
                                self.selectedPlayer = self.selectedTeam.teamRoster[1]
                                self.compareMode = true
                                self.analyzePlayerPressed()
                            }
                        }
                        if CommandLine.arguments.contains("-snapshot-selectcompare") {
                            DispatchQueue.main.async {
                                self.compareMode = true
                                self.selectedPlayer = Player()
                                self.updateSelectionBanner()
                            }
                        }
                        if CommandLine.arguments.contains("-snapshot-roster") {
                            DispatchQueue.main.async {
                                let roster = RosterVC()
                                roster.team = self.selectedTeam
                                roster.onSelect = { _ in }
                                self.navigationController?.pushViewController(roster, animated: false)
                            }
                        }
                        if CommandLine.arguments.contains("-snapshot-roster-other") {
                            self.selectedTeam = self.league.teams[1]
                            self.selectedTeam.getTeamRoster()
                            WebService.instance.teamGroup.notify(queue: .main) {
                                let roster = RosterVC()
                                roster.team = self.selectedTeam
                                roster.onSelect = { _ in }
                                self.navigationController?.pushViewController(roster, animated: false)
                            }
                        }
                        #endif

                    } else {

                        ErrorStateView(message: "Unable to load players. Please verify that you are connected to the internet.") {
                            self.createLeague()
                        }.install(in: self.view)

                    }

                }

            } else {

                ErrorStateView(message: "Unable to load teams. Please verify that you are connected to the internet.") {
                    self.createLeague()
                }.install(in: self.view)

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

        if segue.identifier == "toComparePlayerModel" {

            if let destination = segue.destination as? ComparePlayerModelVC {
                destination.modalPresentationStyle = .fullScreen
                destination.playerOne = comparePlayer
                destination.playerTwo = selectedPlayer

            }

        }

    }

    func analyzeTeamPressed() {

        teamButton.isEnabled = false
        playerButton.isEnabled = false
        LoadingOverlay.shared.showOverlay(view: self.view)
        selectedTeam.getAllStats()
        selectedTeam.setClassTypeImage()
        WebService.instance.teamGroup.notify(queue: .main) {
            LoadingOverlay.shared.hideOverlayView()
            self.performSegue(withIdentifier: "toTeamModel", sender: self.selectedTeam)
            self.teamButton.isEnabled = true
            self.playerButton.isEnabled = true
        }

    }

    func analyzePlayerPressed() {

        playerButton.isEnabled = false
        teamButton.isEnabled = false
        LoadingOverlay.shared.showOverlay(view: self.view)
        selectedPlayer.getAllStats()
        selectedPlayer.setClassTypeImage()

        if (compareMode) {

            comparePlayer?.getAllStats()
            WebService.instance.playerGroup.notify(queue: .main) {
                LoadingOverlay.shared.hideOverlayView()
                self.performSegue(withIdentifier: "toComparePlayerModel", sender: nil)
                self.playerButton.isEnabled = true
                self.teamButton.isEnabled = true
                self.teamButton.isHidden = false
            }

        } else {

            WebService.instance.playerGroup.notify(queue: .main) {
                LoadingOverlay.shared.hideOverlayView()
                self.performSegue(withIdentifier: "toPlayerModel", sender: self.selectedPlayer)
                self.playerButton.isEnabled = true
                self.teamButton.isEnabled = true

            }
        }

    }
}

// MARK: - Table

extension SelectVC: UITableViewDataSource, UITableViewDelegate {

    func numberOfSections(in tableView: UITableView) -> Int {
        1
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        league?.teams.count ?? 0
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        "Team"
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: SelectRowCell.reuseID, for: indexPath) as! SelectRowCell
        let team = league.teams[indexPath.row]
        cell.configure(image: team.image.Image, name: team.teamName, detail: nil,
                      checked: team === selectedTeam)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {

        let team = league.teams[indexPath.row]
        selectedTeam = team
        updateSelectionBanner()

        // Rosters load on demand; make sure this team's is in flight before pushing.
        if team.teamRoster.isEmpty {
            team.getTeamRoster()
        }

        let roster = RosterVC()
        roster.team = team
        roster.onSelect = { [weak self] player in
            guard let self = self else { return }
            // Compare mode: first pick anchors player one (or the pending player
            // from the verdict screen), second pick runs the compare.
            if self.compareMode {
                if self.comparePlayer == nil {
                    self.comparePlayer = self.comparePending ?? player
                } else {
                    self.selectedPlayer = player
                    self.currentPlayerIndex = team.teamRoster.firstIndex { $0 === player } ?? 0
                    self.updateSelectionBanner()
                    self.analyzePlayerPressed()
                    return
                }
            } else {
                self.selectedPlayer = player
                self.currentPlayerIndex = team.teamRoster.firstIndex { $0 === player } ?? 0
            }
            self.updateSelectionBanner()
        }
        navigationController?.pushViewController(roster, animated: true)
    }
}

// MARK: - Row

class SelectRowCell: UITableViewCell {

    static let reuseID = "SelectRowCell"

    private let iconView = UIImageView()
    private let nameLabel = UILabel()
    private let detailLabel = UILabel()
    private var iconLeading: NSLayoutConstraint!

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)

        iconView.contentMode = .scaleAspectFit
        iconView.clipsToBounds = true
        iconView.layer.cornerRadius = 8
        iconView.translatesAutoresizingMaskIntoConstraints = false

        nameLabel.font = Theme.Font.body
        nameLabel.textColor = Theme.textPrimary
        nameLabel.translatesAutoresizingMaskIntoConstraints = false

        detailLabel.font = Theme.Font.caption
        detailLabel.textColor = Theme.textSecondary
        detailLabel.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(iconView)
        contentView.addSubview(nameLabel)
        contentView.addSubview(detailLabel)

        iconLeading = iconView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16)
        NSLayoutConstraint.activate([
            iconLeading,
            iconView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 44),
            iconView.heightAnchor.constraint(equalToConstant: 44),

            nameLabel.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 12),
            nameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            nameLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),

            detailLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            detailLabel.trailingAnchor.constraint(equalTo: nameLabel.trailingAnchor),
            detailLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 2),
            detailLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -10),
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(image: UIImage?, name: String, detail: String?, checked: Bool, indented: Bool = false) {
        iconView.image = image
        nameLabel.text = name
        detailLabel.text = detail
        detailLabel.isHidden = detail == nil
        iconLeading.constant = indented ? 40 : 16
        accessoryType = checked ? .checkmark : .none
    }
}
