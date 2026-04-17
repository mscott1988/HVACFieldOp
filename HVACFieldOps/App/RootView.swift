//
//  RootView.swift
//
//  Top-level router. Shows login until a user is authenticated, then
//  branches to the Dispatcher tab bar (office role) or the Tech tab bar
//  (field role). The web app has both personas — we mirror that here.
//

import SwiftUI

struct RootView: View {
    @EnvironmentObject var session: SessionStore

    var body: some View {
        Group {
            if let user = session.currentUser {
                MainTabs(role: user.role)
            } else {
                LoginView()
            }
        }
    }
}

struct MainTabs: View {
    let role: UserRole

    var body: some View {
        TabView {
            DispatchBoardView()
                .tabItem { Label("Dispatch", systemImage: "calendar.badge.clock") }

            JobListView()
                .tabItem { Label("Jobs", systemImage: "wrench.and.screwdriver.fill") }

            EquipmentProfileView()
                .tabItem { Label("Equipment", systemImage: "gauge.with.dots.needle.bottom.50percent") }

            InvoiceListView()
                .tabItem { Label("Invoices", systemImage: "dollarsign.circle.fill") }

            SettingsView()
                .tabItem { Label("Account", systemImage: "person.crop.circle") }
        }
    }
}
