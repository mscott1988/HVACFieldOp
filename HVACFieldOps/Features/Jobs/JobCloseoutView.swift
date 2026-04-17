//
//  JobCloseoutView.swift
//
//  "Forced completion protocol" — every required checklist item must
//  be checked before the job can close. Customer signs on-device; we
//  rasterize the strokes to PNG and persist them on the invoice.
//

import SwiftUI

struct JobCloseoutView: View {
    let job: Job
    @EnvironmentObject var session: SessionStore
    @Environment(\.dismiss) private var dismiss

    @State private var signatureStrokes: [[CGPoint]] = []
    @State private var currentStroke: [CGPoint] = []
    @State private var signatureFrame: CGSize = .zero
    @State private var showError = false

    private var incomplete: [ChecklistItem] {
        job.checklist.filter { $0.required && !$0.completed }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    progressRing

                    if !incomplete.isEmpty {
                        warningBanner
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Outstanding items").font(.headline)
                        ForEach(incomplete) { item in
                            HStack {
                                Image(systemName: "exclamationmark.circle.fill")
                                    .foregroundStyle(Theme.statusEmergency)
                                Text(item.title)
                                Spacer()
                            }
                        }
                        if incomplete.isEmpty {
                            Label("All required items complete", systemImage: "checkmark.seal.fill")
                                .foregroundStyle(Theme.statusCompleted)
                        }
                    }.cardStyle()

                    SignatureCaptureView(strokes: $signatureStrokes,
                                         currentStroke: $currentStroke,
                                         capturedSize: $signatureFrame)

                    Button("Complete & sign off") {
                        guard incomplete.isEmpty else { showError = true; return }
                        Task { await finish() }
                    }
                    .primaryButtonStyle()
                    .disabled(!incomplete.isEmpty || signatureStrokes.isEmpty)
                }
                .padding(Theme.pad)
            }
            .navigationTitle("Close out Job #\(job.number)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } } }
            .alert("Checklist incomplete", isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("You must complete all required items before closing a job.")
            }
        }
    }

    private func finish() async {
        // Persist the signature onto the associated invoice, if any.
        if var inv = session.invoices.first(where: { $0.jobID == job.id }) {
            inv.customerSignatureBase64 = SignatureImage.base64(
                strokes: signatureStrokes,
                size: signatureFrame == .zero ? CGSize(width: 600, height: 200) : signatureFrame
            )
            try? await session.api.saveInvoice(inv)
        }
        await session.setStatus(.completed, for: job)
        dismiss()
    }

    private var progressRing: some View {
        let done = Double(job.checklist.filter { $0.completed }.count)
        let total = Double(max(job.checklist.count, 1))
        let pct = done / total
        return ZStack {
            Circle().stroke(Theme.surfaceAlt, lineWidth: 14)
            Circle().trim(from: 0, to: pct)
                .stroke(Theme.brandRed, style: .init(lineWidth: 14, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack {
                Text("\(Int(pct * 100))%").font(.largeTitle).fontWeight(.black)
                Text("ready").font(.caption).foregroundStyle(.secondary)
            }
        }
        .frame(width: 160, height: 160)
        .frame(maxWidth: .infinity)
    }

    private var warningBanner: some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.white)
            Text("\(incomplete.count) required item\(incomplete.count == 1 ? "" : "s") missing — job cannot close.")
                .font(.subheadline).foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Theme.statusEmergency)
        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusMd))
    }
}

// MARK: Signature capture

struct SignatureCaptureView: View {
    @Binding var strokes: [[CGPoint]]
    @Binding var currentStroke: [CGPoint]
    @Binding var capturedSize: CGSize

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Customer signature").font(.headline)
                Spacer()
                Button("Clear") { strokes = []; currentStroke = [] }.font(.caption)
            }
            GeometryReader { geo in
                ZStack {
                    RoundedRectangle(cornerRadius: Theme.radiusMd)
                        .strokeBorder(Theme.hairline, lineWidth: 1)
                        .background(Theme.surface)

                    Canvas { ctx, _ in
                        for stroke in strokes + [currentStroke] {
                            guard stroke.count > 1 else { continue }
                            var path = Path()
                            path.move(to: stroke[0])
                            for p in stroke.dropFirst() { path.addLine(to: p) }
                            ctx.stroke(path, with: .color(Theme.ink), lineWidth: 2)
                        }
                    }
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { v in currentStroke.append(v.location) }
                            .onEnded { _ in
                                strokes.append(currentStroke)
                                currentStroke = []
                            }
                    )

                    if strokes.isEmpty && currentStroke.isEmpty {
                        Text("Sign here")
                            .foregroundStyle(.secondary)
                            .allowsHitTesting(false)
                    }
                }
                .onAppear { capturedSize = geo.size }
                .onChange(of: geo.size) { _, new in capturedSize = new }
            }
            .frame(height: 160)
        }
        .cardStyle()
    }
}
