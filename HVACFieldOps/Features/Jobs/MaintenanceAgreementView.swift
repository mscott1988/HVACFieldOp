//
//  MaintenanceAgreementView.swift
//
//  Mirrors the web app's "Comfort Shield Pro — $49.95/mo" agreement
//  screen. Customer signs on-device, agreement flips Active and can
//  be emailed to the customer (stubbed for demo).
//

import SwiftUI

struct MaintenanceAgreementView: View {
    let customer: Customer
    @Environment(\.dismiss) private var dismiss

    @State private var strokes: [[CGPoint]] = []
    @State private var current: [CGPoint] = []
    @State private var frame: CGSize = .zero
    @State private var signed = false
    @State private var emailCustomer = true

    private let plan = MaintenancePlan(
        name: "Comfort Shield Pro",
        monthlyPriceCents: 4995,
        active: false,
        signedAt: nil,
        signatureBase64: nil
    )

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    planCard
                    customerCard
                    SignatureCaptureView(strokes: $strokes, currentStroke: $current, capturedSize: $frame)

                    Toggle("Email confirmation to customer", isOn: $emailCustomer).font(.subheadline)

                    Button("Activate agreement") { sign() }
                        .primaryButtonStyle()
                        .disabled(strokes.isEmpty)
                }
                .padding(Theme.pad)
            }
            .navigationTitle("Maintenance Agreement")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } } }
            .overlay {
                if signed { successOverlay }
            }
        }
    }

    private var planCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(plan.name).font(.title3).fontWeight(.bold)
                Spacer()
                Text("\(Currency.fmt(plan.monthlyPriceCents))/mo")
                    .font(.headline).foregroundStyle(Theme.brandRed)
            }
            ForEach(features, id: \.self) { f in
                HStack {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.statusCompleted)
                    Text(f)
                    Spacer()
                    Text("Included").font(.caption).foregroundStyle(.secondary)
                }
            }
        }.cardStyle()
    }

    private var customerCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Customer").font(.caption).foregroundStyle(.secondary)
            Text(customer.name).fontWeight(.bold)
            Text(customer.address).font(.subheadline).foregroundStyle(.secondary)
            Text(customer.email).font(.caption).foregroundStyle(.secondary)
            Text(Date(), style: .date).font(.caption).foregroundStyle(.secondary)
        }.cardStyle()
    }

    private var successOverlay: some View {
        ZStack {
            Color.black.opacity(0.5).ignoresSafeArea()
            VStack(spacing: 12) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 60)).foregroundStyle(Theme.statusCompleted)
                Text("Agreement Active").font(.title2).fontWeight(.bold).foregroundStyle(.white)
                if emailCustomer {
                    Text("Emailed to \(customer.email)").font(.caption).foregroundStyle(.white.opacity(0.85))
                }
            }
            .padding(32)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
        }
        .task {
            try? await Task.sleep(nanoseconds: 1_300_000_000)
            dismiss()
        }
    }

    private let features = [
        "2 preventive maintenance visits / year",
        "Priority emergency dispatch",
        "15% discount on parts & labor",
        "No overtime fees",
        "Annual refrigerant check & EPA log"
    ]

    private func sign() {
        signed = true
    }
}
