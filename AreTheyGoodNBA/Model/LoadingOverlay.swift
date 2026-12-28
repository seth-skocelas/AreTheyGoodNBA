//
//  LoadingOverlay.swift
//  AreTheyGoodNBA
//
//  Created by Seth Skocelas on 2/5/23.
//  Source: stackoverflow.com/questions/27960556/loading-an-overlay-when-running-long-tasks-in-ios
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
        overlayView.frame = view.bounds
        overlayView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        overlayView.backgroundColor = UIColor.black.withAlphaComponent(0.55)
        overlayView.clipsToBounds = true

        activityIndicator.activityIndicatorViewStyle = .medium
        activityIndicator.color = .white
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        overlayView.addSubview(activityIndicator)

        label.text = "Loading…"
        label.font = Theme.body(14)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        overlayView.addSubview(label)

        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: overlayView.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: overlayView.centerYAnchor, constant: -12),
            label.centerXAnchor.constraint(equalTo: overlayView.centerXAnchor),
            label.topAnchor.constraint(equalTo: activityIndicator.bottomAnchor, constant: 10),
        ])

        view.addSubview(overlayView)

        activityIndicator.startAnimating()
    }

    public func hideOverlayView() {
        activityIndicator.stopAnimating()
        overlayView.removeFromSuperview()
    }
}
