//
//  MainVC.swift
//  AreTheyGoodNBA
//
//  Created by Seth Skocelas on 8/17/18.
//  Copyright © 2018 Seth Skocelas. All rights reserved.
//
//  UI overhaul Part 3: home rebuilt in code — hero title, league segmented control,
//  season sheet list (replaces the 31-row wheel), primary Select / secondary App Info.
//  All league/season side effects mirror the old UIPickerView delegate exactly.
//

import UIKit

class MainVC: UIViewController {

    var selectedSeason = SEASON_YEAR_CURRENT
    var comparePlayer: Player?
    var currentLeague = WebService.instance.currentLeague

    // UI
    private let titleLabel = UILabel()
    private let leagueSegment = UISegmentedControl(items: leagueSelectArray)
    private let seasonButton = UIButton(type: .system)
    private let appInfoButton = UIButton(type: .system)
    private let selectButton = UIButton(type: .system)

    override func viewDidLoad() {

        super.viewDidLoad()

        view.backgroundColor = Theme.appBackground

        // Home is the root of the nav stack and carries its own hero title — no nav bar.
        navigationController?.setNavigationBarHidden(true, animated: false)

        buildUI()

        if CommandLine.arguments.contains("-snapshot-compareselect") {
            DispatchQueue.main.async { self.selectPressed() }
        }

        if let player = comparePlayer {

            appInfoButton.setTitle("Back", for: .normal)
            titleLabel.text = "Compare \(player.name) to:"

            if player.leagueName == LeagueName.WNBA {
                leagueSegment.selectedSegmentIndex = 1
                selectedSeason = seasonWNBASelectArray[0]
                WebService.instance.SELECTED_SEASON = "Season=\(seasonWNBASelectArray[0])&"
            } else {
                leagueSegment.selectedSegmentIndex = 0
                WebService.instance.SELECTED_SEASON = "Season=\(seasonSelectArray[0])&"
            }

            leagueSegment.isEnabled = false
            leagueSegment.alpha = 0.5

        }

        updateSeasonButtonTitle()
    }

    // MARK: - UI

    private func buildUI() {

        titleLabel.font = Theme.Font.hero
        titleLabel.textColor = Theme.textPrimary
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.text = "AreTheyGood? NBA Edition"
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        leagueSegment.selectedSegmentIndex = currentLeague == .WNBA ? 1 : 0
        leagueSegment.addTarget(self, action: #selector(leagueChanged), for: .valueChanged)
        leagueSegment.translatesAutoresizingMaskIntoConstraints = false

        seasonButton.setTitleColor(Theme.accent, for: .normal)
        seasonButton.titleLabel?.font = Theme.Font.body
        seasonButton.translatesAutoresizingMaskIntoConstraints = false
        seasonButton.addAction(UIAction { [weak self] _ in self?.presentSeasonSheet() }, for: .touchUpInside)

        appInfoButton.setTitle("App Info", for: .normal)
        appInfoButton.setTitleColor(Theme.textSecondary, for: .normal)
        appInfoButton.titleLabel?.font = Theme.Font.body
        appInfoButton.translatesAutoresizingMaskIntoConstraints = false
        appInfoButton.addAction(UIAction { [weak self] _ in self?.appInfoPressed() }, for: .touchUpInside)

        selectButton.setTitle("Select", for: .normal)
        selectButton.setTitleColor(.white, for: .normal)
        selectButton.titleLabel?.font = Theme.Font.body
        selectButton.backgroundColor = Theme.accent
        selectButton.layer.cornerRadius = 12
        selectButton.translatesAutoresizingMaskIntoConstraints = false
        selectButton.addAction(UIAction { [weak self] _ in
            self?.selectPressed()
        }, for: .touchUpInside)

        let buttonRow = UIStackView(arrangedSubviews: [appInfoButton, selectButton])
        buttonRow.distribution = .fillEqually
        buttonRow.spacing = 16
        buttonRow.translatesAutoresizingMaskIntoConstraints = false

        let stack = UIStackView(arrangedSubviews: [titleLabel, leagueSegment, seasonButton])
        stack.axis = .vertical
        stack.spacing = 28
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)
        view.addSubview(buttonRow)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            stack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -24),

            buttonRow.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 24),
            buttonRow.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -24),
            buttonRow.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            buttonRow.heightAnchor.constraint(equalToConstant: 52),
        ])
    }

    private func updateSeasonButtonTitle() {
        seasonButton.setTitle("Season: \(selectedSeason) ▾", for: .normal)
    }

    // MARK: - Actions (side effects mirror the old picker delegate)

    @objc private func leagueChanged() {

        if leagueSegment.selectedSegmentIndex == 0 {
            WebService.instance.SELECTED_LEAGUE = "LeagueID=00&"
            WebService.instance.currentLeague = LeagueName.NBA
            currentLeague = LeagueName.NBA
            WebService.instance.SELECTED_SEASON = "Season=\(seasonSelectArray[0])&"
            selectedSeason = seasonSelectArray[0]
        } else {
            WebService.instance.SELECTED_LEAGUE = "LeagueID=10&"
            WebService.instance.currentLeague = LeagueName.WNBA
            currentLeague = LeagueName.WNBA
            WebService.instance.SELECTED_SEASON = "Season=\(seasonWNBASelectArray[0])&"
            selectedSeason = seasonWNBASelectArray[0]
        }

        updateSeasonButtonTitle()
    }

    private func presentSeasonSheet() {

        let sheet = SeasonSheetController()
        sheet.seasons = currentLeague == .WNBA ? seasonWNBASelectArray : seasonSelectArray
        sheet.selectedSeason = selectedSeason
        sheet.onSelect = { [weak self] season in
            self?.selectedSeason = season
            WebService.instance.SELECTED_SEASON = "Season=\(season)&"
            self?.updateSeasonButtonTitle()
        }
        sheet.modalPresentationStyle = .pageSheet
        present(sheet, animated: true)
    }

    private func appInfoPressed() {

        if comparePlayer != nil {
            navigationController?.popToRootViewController(animated: true)
        } else {
            performSegue(withIdentifier: "toAppInfo", sender: nil)
        }
    }

    private func selectPressed() {
        performSegue(withIdentifier: "toSelect", sender: selectedSeason)
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {

        if segue.identifier == "toSelect" {
            if let destination = segue.destination as? SelectVC {

                destination.modalPresentationStyle = .fullScreen

                destination.selectedSeason = selectedSeason

                if let player = comparePlayer {
                    destination.comparePlayer = player
                }
            }
        }
    }
}

// MARK: - Season sheet

/// Sheet list replacing the 31-row season wheel: checkmark on the current pick,
/// selection applies the same side effects the wheel's didSelectRow did.
private class SeasonSheetController: UIViewController, UITableViewDataSource, UITableViewDelegate {

    var seasons: [String] = []
    var selectedSeason = ""
    var onSelect: ((String) -> Void)?

    private let doneButton = UIButton(type: .system)
    private let table = UITableView(frame: .zero, style: .insetGrouped)

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = Theme.appBackground

        doneButton.setTitle("Done", for: .normal)
        doneButton.setTitleColor(Theme.accent, for: .normal)
        doneButton.titleLabel?.font = Theme.Font.body
        doneButton.translatesAutoresizingMaskIntoConstraints = false
        doneButton.addAction(UIAction { [weak self] _ in self?.dismiss(animated: true) }, for: .touchUpInside)

        table.dataSource = self
        table.delegate = self
        table.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        table.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(doneButton)
        view.addSubview(table)

        NSLayoutConstraint.activate([
            doneButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            doneButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),

            table.topAnchor.constraint(equalTo: doneButton.bottomAnchor, constant: 8),
            table.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            table.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            table.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        seasons.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        cell.textLabel?.text = seasons[indexPath.row]
        cell.textLabel?.font = Theme.Font.body
        cell.accessoryType = seasons[indexPath.row] == selectedSeason ? .checkmark : .none
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        onSelect?(seasons[indexPath.row])
        dismiss(animated: true)
    }
}
