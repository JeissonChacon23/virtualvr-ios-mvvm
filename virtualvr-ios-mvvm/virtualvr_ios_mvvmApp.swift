//
//  virtualvr_ios_mvvmApp.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 16/11/25.
//

import SwiftUI
import FirebaseCore  // ✅ Solo lo necesario

// MARK: - App Delegate

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil
    ) -> Bool {
        // Configurar Firebase
        FirebaseApp.configure()
        return true
    }
}

// MARK: - App Entry Point

@main
struct virtualvr_ios_mvvmApp: App {
    init() {
        FirebaseApp.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
