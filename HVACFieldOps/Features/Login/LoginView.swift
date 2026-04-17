//
//  LoginView.swift
//
//  Mirrors the web sign-in screen: email + password, forgot link,
//  "remember me for 30 days", and a "Try Live Demo" shortcut.
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var session: SessionStore
    @State private var email = ""
    @State private var password = ""
    @State private var rememberMe = true

    var body: some View {
        ZStack {
            Theme.brandNavy.ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer(minLength: 40)

                // Wordmark
                VStack(spacing: 8) {
                    Image(systemName: "wrench.adjustable.fill")
                        .font(.system(size: 56, weight: .bold))
                        .foregroundStyle(.white)
                    Text("Cowboys HvacPro")
                        .font(.system(size: 32, weight: .black))
                        .foregroundStyle(.white)
                    Text("Field Service · Dallas–Fort Worth")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))
                }

                // Card
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Email").font(.caption).foregroundStyle(.secondary)
                        TextField("tech@cowboysac.com", text: $email)
                            .textFieldStyle(.roundedBorder)
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Password").font(.caption).foregroundStyle(.secondary)
                            Spacer()
                            Button("Forgot password?") { }
                                .font(.caption)
                        }
                        SecureField("••••••••", text: $password)
                            .textFieldStyle(.roundedBorder)
                    }

                    Toggle("Remember me for 30 days", isOn: $rememberMe)
                        .font(.subheadline)

                    Button {
                        Task { await session.login(email: email, password: password) }
                    } label: {
                        if session.isLoading {
                            ProgressView().tint(.white)
                        } else {
                            Text("Sign in")
                        }
                    }
                    .primaryButtonStyle()
                    .disabled(session.isLoading)

                    Button {
                        email = "demo@cowboysac.com"; password = "demo"
                        Task { await session.login(email: email, password: password) }
                    } label: {
                        Text("Try Live Demo")
                    }
                    .secondaryButtonStyle()
                }
                .padding(20)
                .background(Theme.surface)
                .clipShape(RoundedRectangle(cornerRadius: Theme.radiusLg))
                .padding(.horizontal, 24)

                if let err = session.errorMessage {
                    Text(err).font(.footnote).foregroundStyle(.white.opacity(0.9))
                }

                Spacer()
                Text("v0.1.0 · Built by HVAC, for HVAC")
                    .font(.caption2).foregroundStyle(.white.opacity(0.6))
                    .padding(.bottom, 12)
            }
        }
    }
}

#Preview {
    LoginView().environmentObject(SessionStore(api: MockAPIService()))
}
