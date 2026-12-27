//
//  RosterVC.swift
//  AreTheyGoodNBA
//
//  Drill-in roster screen: pushed from SelectVC when a team is tapped.
//  Tapping a player hands it back through onSelect and pops.
//

import UIKit

final class RosterVC: UIViewController, UITableViewDataSource, UITableViewDelegate {

    var team: Team!
    var onSelect: ((Player) -> Void)?

    private let table = UITableView(frame: .zero, style: .insetGrouped)

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = Theme.appBackground
        navigationItem.title = team.teamName

        table.dataSource = self
        table.delegate = self
        table.register(SelectRowCell.self, forCellReuseIdentifier: SelectRowCell.reuseID)
        table.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(table)

        NSLayoutConstraint.activate([
            table.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            table.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            table.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            table.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
        ])

        // Headshots load async; refresh once they land.
        if team.teamRoster.isEmpty {
            team.getTeamRoster()
        }
        WebService.instance.teamGroup.notify(queue: .main) { [weak self] in
            self?.table.reloadData()
        }
        team.teamRoster.forEach { $0.setClassTypeImage() }
        WebService.instance.playerGroup.notify(queue: .main) { [weak self] in
            self?.table.reloadData()
        }
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        team.teamRoster.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: SelectRowCell.reuseID, for: indexPath) as! SelectRowCell
        let player = team.teamRoster[indexPath.row]
        let detail = [player.position, player.jerseyNumber].filter { !$0.isEmpty }.joined(separator: " · ")
        cell.configure(image: player.image.Image, name: player.name,
                      detail: detail.isEmpty ? nil : detail, checked: false)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        onSelect?(team.teamRoster[indexPath.row])
        navigationController?.popViewController(animated: true)
    }
}
