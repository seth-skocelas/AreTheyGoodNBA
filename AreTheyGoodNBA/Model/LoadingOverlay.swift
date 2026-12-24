//
//  LoadingOverlay.swift
//  AreTheyGoodNBA
//
//  Created by Seth Skocelas on 2/5/23.
//  Source: stackoverflow.com/questions/27960556/loading-an-overlay-when-running-long-tasks-in-ios
//  Modernized for the UI overhaul (Part 2): full-view dim + medium spinner + label,
//  adaptive to light/dark. Same showOverlay/hideOverlayView API as before.
//

import Foundation
import UIKit

public class LoadingOverlay{

var overlayView = UIView()
var activityIndicator = UIActivityIndicatorView()
var label = UILabel()

class var shared: LoadingOverlay {
    struct Static {
        static let instance: LoadingOverlay = LoadingOverlay()
    }
    return Static.instance
}

    public func showOverlay(view: UIView) {
        overlayView.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        overlayView.translatesAutoresizingMaskIntoConstraints = false

        activityIndicator = UIActivityIndicatorView(activityIndicatorStyle: .medium)
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.startAnimating()

        label = UILabel()
        label.text = "Analyzing…"
        label.font = Theme.Font.caption
        label.textColor = Theme.textSecondary
        label.translatesAutoresizingMaskIntoConstraints = false

        let stack = UIStackView(arrangedSubviews: [activityIndicator, label])
        stack.axis = .vertical
        stack.spacing = 10
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        overlayView.addSubview(stack)
        view.addSubview(overlayView)

        NSLayoutConstraint.activate([
            overlayView.topAnchor.constraint(equalTo: view.topAnchor),
            overlayView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            overlayView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            overlayView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            stack.centerXAnchor.constraint(equalTo: overlayView.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: overlayView.centerYAnchor),
        ])
    }

    public func hideOverlayView() {
        activityIndicator.stopAnimating()
        overlayView.removeFromSuperview()
    }
}
