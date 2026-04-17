//
//  TagScannerView.swift
//
//  Live OCR equipment-tag scanner. Real VisionKit `DataScannerViewController`
//  accumulates recognized text over a few seconds, then `NameplateParser`
//  extracts brand / model / serial / SEER / tonnage / refrigerant.
//
//  Simulator fallback: the scanner isn't available, so we show a single
//  "Simulate scan" button with fixture data (faded York nameplate).
//

import SwiftUI
import VisionKit

struct TagScannerView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var recognized: [String] = []
    @State private var parsed: NameplateResult?
    @State private var isAnalyzing = false

    private var scannerAvailable: Bool {
        if #available(iOS 16.0, *) {
            return DataScannerViewController.isSupported
                && DataScannerViewController.isAvailable
        }
        return false
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                if scannerAvailable, parsed == nil {
                    if #available(iOS 16.0, *) {
                        DataScannerRepresentable(recognizedStrings: $recognized) { dismiss() }
                            .ignoresSafeArea()
                    }
                }

                VStack {
                    Spacer()
                    if let p = parsed {
                        resultCard(p)
                    } else if scannerAvailable {
                        liveControls
                    } else {
                        simulatorFallback
                    }
                }
                .padding(.bottom, 24)
            }
            .navigationTitle("Scan Tag")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }.tint(.white)
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
        }
    }

    // MARK: live-scan controls

    private var liveControls: some View {
        VStack(spacing: 10) {
            if !recognized.isEmpty {
                Text("\(recognized.count) text regions detected")
                    .font(.caption).foregroundStyle(.white.opacity(0.9))
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(.ultraThinMaterial, in: Capsule())
            } else {
                Text("Align the data plate inside the viewfinder")
                    .font(.caption).foregroundStyle(.white.opacity(0.8))
            }

            HStack(spacing: 12) {
                Button {
                    recognized.removeAll()
                } label: {
                    Label("Reset", systemImage: "arrow.counterclockwise")
                }
                .secondaryButtonStyle()

                Button {
                    isAnalyzing = true
                    let result = NameplateParser.parse(recognized)
                    parsed = result
                    isAnalyzing = false
                } label: {
                    if isAnalyzing { ProgressView().tint(.white) }
                    else { Label("Analyze", systemImage: "sparkles") }
                }
                .primaryButtonStyle()
                .disabled(recognized.isEmpty)
            }
            .padding(.horizontal, 24)
        }
    }

    private var simulatorFallback: some View {
        VStack(spacing: 12) {
            Text("Camera unavailable in simulator")
                .font(.caption).foregroundStyle(.white.opacity(0.8))

            Button("Simulate scan (demo)") {
                let fixture = [
                    "YORK",
                    "AFFINITY SERIES",
                    "MODEL NO YXV60B21S",
                    "SERIAL NO  YK-9182-4471",
                    "TONS 5.0   SEER 20",
                    "REFRIG R-410A   FACTORY CHG 9.2 LBS",
                    "DATE  03/2022"
                ]
                recognized = fixture
                parsed = NameplateParser.parse(fixture)
            }
            .primaryButtonStyle()
            .padding(.horizontal, 24)
        }
    }

    // MARK: result card
    private func resultCard(_ r: NameplateResult) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Captured").font(.headline)
                Spacer()
                Label("Parsed", systemImage: "checkmark.seal.fill")
                    .font(.caption).foregroundStyle(Theme.statusCompleted)
            }
            kv("Brand",       r.brand ?? "—")
            kv("Model",       r.model ?? "—")
            kv("Serial",      r.serial ?? "—")
            kv("Tonnage",     r.tonnage.map { String(format: "%.1f", $0) } ?? "—")
            kv("SEER",        r.seer.map { String(format: "%.1f", $0) } ?? "—")
            kv("Refrigerant", r.refrigerantType ?? "—")
            kv("Charge",      r.chargeLbs.map { String(format: "%.1f lbs", $0) } ?? "—")

            HStack {
                Button("Rescan") { parsed = nil; recognized.removeAll() }
                    .secondaryButtonStyle()
                Button("Save to profile") { dismiss() }
                    .primaryButtonStyle()
            }
            .padding(.top, 8)

            if !r.rawLines.isEmpty {
                DisclosureGroup("Raw OCR (\(r.rawLines.count) lines)") {
                    VStack(alignment: .leading, spacing: 2) {
                        ForEach(Array(r.rawLines.enumerated()), id: \.offset) { _, line in
                            Text(line).font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                }
                .font(.caption)
            }
        }
        .padding(16)
        .background(Theme.surface)
        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusLg))
        .padding(.horizontal, 20)
    }

    private func kv(_ k: String, _ v: String) -> some View {
        HStack {
            Text(k).foregroundStyle(.secondary)
            Spacer()
            Text(v).fontWeight(.semibold)
        }
        .font(.subheadline)
    }
}
