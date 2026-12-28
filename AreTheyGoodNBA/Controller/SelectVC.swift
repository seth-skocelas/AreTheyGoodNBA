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
    var compareMode = false;
    
    @IBOutlet weak var teamPicker: UIPickerView!
    @IBOutlet weak var playerPicker: UIPickerView!
    @IBOutlet weak var playerButton: UIButton!
    @IBOutlet weak var teamButton: UIButton!
    @IBOutlet weak var seasonLabel: UILabel!
    
    
    override func viewDidLoad() {
        
        super.viewDidLoad()
        
        if selectedSeason != nil {
            seasonLabel.text = selectedSeason
        }
        
        teamPicker.delegate = self
        teamPicker.dataSource = self
        
        playerPicker.delegate = self
        playerPicker.dataSource = self
        
        createLeague()
        
        if let player = comparePlayer {
            teamButton.isHidden = true
            compareMode = true
            print("SelectVC: \(player.name)")
        }
        
        //2544 = Lebron
        //1628372 = DSJ

        #if DEBUG
        let args = CommandLine.arguments
        func whenRosterReady(_ action: @escaping () -> Void, _ attempt: Int = 0) {
            if self.selectedTeam.teamRoster.count > 0 {
                action()
            } else if attempt < 12 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { whenRosterReady(action, attempt + 1) }
            }
        }
        if args.contains("-snapshot-verdict") { whenRosterReady { self.analyzePlayerPressed(self) } }
        if args.contains("-snapshot-teamverdict") { whenRosterReady { self.analyzeTeamPressed(self) } }
        if args.contains("-snapshot-compareverdict") { whenRosterReady { self.analyzePlayerPressed(self) } }
        #endif
    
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
                
                self.teamPicker.reloadAllComponents()
                
                self.league.loadTeamStandings()
                
                
                self.selectedTeam = self.league.teams[0]
                self.league.teams[0].getTeamRoster()
                self.teamButton.isEnabled = true
            
                WebService.instance.teamGroup.notify(queue: .main) {
                
                    if self.selectedTeam.teamRoster.count != 0 {
                        
                        self.playerPicker.reloadAllComponents()
                        self.playerButton.isEnabled = true
                        
                        self.selectedPlayer = self.selectedTeam.teamRoster[0]
                        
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
        
        if segue.identifier == "toComparePlayerModel" {
            
            if let destination = segue.destination as? ComparePlayerModelVC {
                
                destination.modalPresentationStyle = .fullScreen
                destination.playerOne = comparePlayer
                destination.playerTwo = selectedPlayer
                
            }
            
        }
        
    }
    
    
    @IBAction func analyzeTeamPressed(_ sender: Any) {
        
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
    

    @IBAction func analyzePlayerPressed(_ sender: Any) {
        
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
    
    @IBAction func seasonPressed(_ sender: Any) {
        dismiss(animated: true, completion: nil)
    }
    
}

extension SelectVC: UIPickerViewDelegate, UIPickerViewDataSource {

    func pickerView(_ pickerView: UIPickerView, attributedTitleForRow row: Int, forComponent component: Int) -> NSAttributedString? {
        
        var attributedString = NSAttributedString()
        
        if pickerView.tag == 1 {
            
            let team = league.teams[row]
            attributedString = NSAttributedString(string: team.teamName, attributes: [NSAttributedStringKey.foregroundColor : UIColor.white])
            
        } else if pickerView.tag == 2 {
            
            let player = selectedTeam.teamRoster[row]
            attributedString = NSAttributedString(string: player.name, attributes: [NSAttributedStringKey.foregroundColor : UIColor.white])
        }
        
        return attributedString
        
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        
        if pickerView.tag == 1 {
            return league.teams.count
        }
        
        else if pickerView.tag == 2 {

            return selectedTeam.teamRoster.count

        }
        
        return 0
        
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        
        if pickerView.tag == 1 {
            
            selectedTeam = league.teams[row]
            selectedTeam.getTeamRoster()
            
            WebService.instance.teamGroup.notify(queue: .main) {
                
                if self.selectedTeam.teamRoster.count != 0 {
                    
                    self.selectedPlayer = self.selectedTeam.teamRoster[0]
                    self.playerPicker.reloadAllComponents()
                    self.playerPicker.selectRow(0, inComponent: 0, animated: true)
                    
                }
                
            }
            
        }
        
        if pickerView.tag == 2 {
            
            currentPlayerIndex = row
            
            if selectedTeam.teamRoster.count != 0 {
                selectedPlayer = selectedTeam.teamRoster[row]
            }
            
        }
        
    }
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
}

    


