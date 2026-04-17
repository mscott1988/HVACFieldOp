//
//  HVACFieldOpsApp.swift
//
//  App entry point. For the Cowboys AC demo we inject a MockAPIService
//  so the app runs without a backend. Swap to LiveAPIService in a later
//  milestone once the /fsmready API is wired up.
//

import SwiftUI

@main
struct HVACFieldOpsApp: App {

    @StateObject private var session = SessionStore(api: MockAPIService())

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(session)
                .tint(Theme.brandRed)
        }
    }
}
