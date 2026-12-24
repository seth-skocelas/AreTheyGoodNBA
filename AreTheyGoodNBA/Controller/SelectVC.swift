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
    var compareMode = false;

    // UI
    private let table = UITableView(frame: .zero, style: .insetGrouped)
    private let teamButton = UIButton(type: .system)
    private let playerButton = UIButton(type: .system)

    override func viewDidLoad() {

        super.viewDidLoad()

        view.backgroundColor = Theme.appBackground
        navigationItem.title = selectedSeason
        navigationController?.setNavigationBarHidden(false, animated: false)

        buildUI()
        createLeague()

        if let player = comparePlayer {
            teamButton.isHidden = true
            compareMode = true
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

        view.addSubview(table)
        view.addSubview(buttonRow)

        NSLayoutConstraint.activate([
            table.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            table.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            table.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),

            buttonRow.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 24),
            buttonRow.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -24),
            buttonRow.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            buttonRow.heightAnchor.constraint(equalToConstant: 52),
            buttonRow.topAnchor.constraint(equalTo: table.bottomAnchor, constant: 12),
        ])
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

                        self.loadRosterHeadshots()
                        self.table.reloadData()
                        self.playerButton.isEnabled = true

                        self.selectedPlayer = self.selectedTeam.teamRoster[0]

                        #if DEBUG
                        if CommandLine.arguments.contains("-snapshot-verdict") {
                            DispatchQueue.main.async { self.analyzePlayerPressed() }
                        }
                        if CommandLine.arguments.contains("-snapshot-verdict-team") {
                            DispatchQueue.main.async { self.analyzeTeamPressed() }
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
        2
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        section == 0 ? (league?.teams.count ?? 0) : selectedTeam.teamRoster.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        section == 0 ? "Team" : "Roster"
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: SelectRowCell.reuseID, for: indexPath) as! SelectRowCell

        if indexPath.section == 0 {
            let team = league.teams[indexPath.row]
            cell.configure(image: team.image.Image, name: team.teamName, detail: nil,
                          checked: team === selectedTeam)
        } else {
            let player = selectedTeam.teamRoster[indexPath.row]
            let detail = [player.position, player.jerseyNumber].filter { !$0.isEmpty }.joined(separator: " · ")
            cell.configure(image: player.image.Image, name: player.name, detail: detail.isEmpty ? nil : detail,
                          checked: player === selectedPlayer)
        }

        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {

        if indexPath.section == 0 {

            selectedTeam = league.teams[indexPath.row]
            selectedTeam.getTeamRoster()

            WebService.instance.teamGroup.notify(queue: .main) {

                if self.selectedTeam.teamRoster.count != 0 {

                    self.selectedPlayer = self.selectedTeam.teamRoster[0]
                    self.loadRosterHeadshots()
                    self.table.reloadData()

                }

            }

        }

        if indexPath.section == 1 {

            currentPlayerIndex = indexPath.row

            if selectedTeam.teamRoster.count != 0 {
                selectedPlayer = selectedTeam.teamRoster[indexPath.row]
                table.reloadData()
            }

        }
    }
}

// MARK: - Row

private class SelectRowCell: UITableViewCell {

    static let reuseID = "SelectRowCell"

    private let iconView = UIImageView()
    private let nameLabel = UILabel()
    private let detailLabel = UILabel()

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

        NSLayoutConstraint.activate([
            iconView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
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

    func configure(image: UIImage?, name: String, detail: String?, checked: Bool) {
        iconView.image = image
        nameLabel.text = name
        detailLabel.text = detail
        detailLabel.isHidden = detail == nil
        accessoryType = checked ? .checkmark : .none
    }
}
