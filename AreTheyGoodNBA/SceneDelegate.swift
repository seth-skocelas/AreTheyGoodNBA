//
//  SceneDelegate.swift
//  AreTheyGoodNBA
//
//  Created by Seth Skocelas on 12/18/26.
//  Copyright © 2026 Seth Skocelas. All rights reserved.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    
    var window: UIWindow?
    
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        
        let window = UIWindow(windowScene: windowScene)
        // UI overhaul Part 2: real navigation stack — the storyboard's show segues now push
        // instead of falling back to full-screen modal presentation.
        guard let mainVC = UIStoryboard(name: "Main", bundle: nil).instantiateInitialViewController() else { return }
        window.rootViewController = UINavigationController(rootViewController: mainVC)
        window.makeKeyAndVisible()
        self.window = window

        #if DEBUG
        // Launch-arg snapshot hook (UI overhaul verification): push a screen without taps.
        if CommandLine.arguments.contains("-snapshot-select") || CommandLine.arguments.contains("-snapshot-select-wnba") {
            let wnba = CommandLine.arguments.contains("-snapshot-select-wnba")
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                guard let nav = window.rootViewController as? UINavigationController,
                      let top = nav.topViewController else { return }
                if wnba, let main = top as? MainVC {
                    WebService.instance.SELECTED_LEAGUE = "LeagueID=10&"
                    WebService.instance.currentLeague = .WNBA
                    WebService.instance.SELECTED_SEASON = "Season=\(seasonWNBASelectArray[0])&"
                    main.selectedSeason = seasonWNBASelectArray[0]
                }
                if let main = top as? MainVC {
                    main.performSegue(withIdentifier: "toSelect", sender: nil)
                }
            }
        }
        #endif
    }
    
}
