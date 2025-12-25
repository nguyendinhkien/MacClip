//
//  MacClipApp.swift
//  MacClip
//
//  Created by kiennd on 25/12/25.
//

import SwiftUI

@main
struct MacClipApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
        
        var body: some Scene {
            Settings {
                EmptyView()
            }
        }
}
