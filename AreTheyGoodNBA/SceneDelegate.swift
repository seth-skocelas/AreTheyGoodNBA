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
        window.rootViewController = UIStoryboard(name: "Main", bundle: nil).instantiateInitialViewController()
        window.makeKeyAndVisible()
        self.window = window

        #if DEBUG
        snapshotHooks()
        #endif
    }

    #if DEBUG
    // Headless capture hooks: `simctl launch <udid> <bundle> -snapshot-<screen>` drives the flow without taps.
    private func snapshotHooks() {
        let args = CommandLine.arguments
        if let main = window?.rootViewController as? MainVC {
            if args.contains("-snapshot-select") {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    main.performSegue(withIdentifier: "toSelect", sender: main.selectedSeason)
                }
            }
            if args.contains("-snapshot-appinfo") {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    main.performSegue(withIdentifier: "toAppInfo", sender: nil)
                }
            }
        }
    }
    #endif
    
}
