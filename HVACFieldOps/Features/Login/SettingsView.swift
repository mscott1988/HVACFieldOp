import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var session: SessionStore

    var body: some View {
        NavigationStack {
            List {
                if let user = session.currentUser {
                    Section("Signed in") {
                        LabeledContent("Name", value: user.name)
                        LabeledContent("Email", value: user.email)
                        LabeledContent("Role", value: user.role.rawValue.capitalized)
                    }
                }
                Section("Company") {
                    LabeledContent("Tenant", value: "Cowboys AC")
                    LabeledContent("Region", value: "Dallas–Fort Worth, TX")
                }
                Section("About") {
                    LabeledContent("App", value: "Cowboys HvacPro 0.1.0")
                    LabeledContent("Backend", value: "Mock API (demo)")
                }
                Section {
                    Button("Sign out", role: .destructive) { session.logout() }
                }
            }
            .navigationTitle("Account")
        }
    }
}
