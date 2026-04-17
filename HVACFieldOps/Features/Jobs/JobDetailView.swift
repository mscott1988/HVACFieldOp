//
//  JobDetailView.swift
//
//  Service Call Job screen — mirrors the web demo's Job #1001 layout:
//  header with job number + tech, customer + address, timeline of
//  status events, diagnosis notes, photos/notes, invoice summary, and
//  the enforced closeout checklist at the bottom.
//

import SwiftUI

struct JobDetailView: View {
    let job: Job
    @EnvironmentObject var session: SessionStore
    @State private var showCheckout = false
    @State private var showPhoto = false
    @State private var showAgreement = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                customerBlock
                timelineBlock
                checklistBlock
                photosBlock
                invoiceBlock
                actionButtons
            }
            .padding(Theme.pad)
        }
        .background(Theme.surface)
        .navigationTitle("Job #\(job.number)")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showCheckout) { JobCloseoutView(job: job) }
        .sheet(isPresented: $showPhoto)    { PhotoCaptureView(job: job) }
        .sheet(isPresented: $showAgreement) {
            if let cust = session.customer(job.customerID) {
                MaintenanceAgreementView(customer: cust)
            }
        }
    }

    // MARK: pieces
    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                StatusPill(status: job.status)
                if job.priority == .emergency {
                    Text("EMERGENCY")
                        .font(.caption2).fontWeight(.bold)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(Theme.statusEmergency).clipShape(Capsule())
                }
                Spacer()
                Text(job.scheduledAt, format: .dateTime.weekday().hour().minute())
                    .font(.caption).foregroundStyle(.secondary)
            }
            Text(job.type.rawValue)
                .font(.title3).fontWeight(.bold)
            if let tech = session.technician(job.technicianID) {
                Label(tech.name + " · EPA \(tech.epaCertification.rawValue)",
                      systemImage: "person.badge.shield.checkmark.fill")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    private var customerBlock: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Customer").font(.caption).foregroundStyle(.secondary)
            Text(session.customer(job.customerID)?.name ?? "—").font(.headline)
            Text(job.address).font(.subheadline).foregroundStyle(.secondary)
            if !job.notes.isEmpty {
                Text(job.notes).font(.subheadline).padding(.top, 4)
            }
        }.cardStyle()
    }

    private var timelineBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Timeline").font(.headline)
            ForEach(job.timeline) { evt in
                HStack(alignment: .top, spacing: 10) {
                    Circle().fill(Theme.brandRed).frame(width: 8, height: 8).padding(.top, 6)
                    VStack(alignment: .leading) {
                        Text(evt.kind.rawValue.replacingOccurrences(of: "_", with: " ").capitalized)
                            .font(.subheadline).fontWeight(.semibold)
                        Text(evt.at, format: .dateTime.hour().minute())
                            .font(.caption).foregroundStyle(.secondary)
                        if let note = evt.note {
                            Text(note).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    Spacer()
                }
            }
            if job.timeline.isEmpty {
                Text("Not yet dispatched").font(.caption).foregroundStyle(.secondary)
            }
        }.cardStyle()
    }

    private var checklistBlock: some View {
        let done = job.checklist.filter { $0.completed }.count
        let total = job.checklist.count
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Closeout checklist").font(.headline)
                Spacer()
                Text("\(done)/\(total)").font(.caption).foregroundStyle(.secondary)
            }
            ProgressView(value: Double(done), total: Double(max(total, 1)))
                .tint(Theme.brandRed)
            ForEach(job.checklist) { item in
                Button {
                    Task { await session.toggleChecklistItem(jobID: job.id, itemID: item.id, completed: !item.completed) }
                } label: {
                    HStack {
                        Image(systemName: item.completed ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(item.completed ? Theme.statusCompleted : .secondary)
                        Text(item.title)
                            .foregroundStyle(.primary)
                            .strikethrough(item.completed)
                        if item.required { Text("·required").font(.caption2).foregroundStyle(.red.opacity(0.7)) }
                        Spacer()
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }.cardStyle()
    }

    private var photosBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Photos").font(.headline)
                Spacer()
                Button { showPhoto = true } label: {
                    Label("Capture", systemImage: "camera.fill").font(.subheadline)
                }
            }
            if job.photos.isEmpty {
                Text("No photos yet. Before / during / after photos are required to close out.")
                    .font(.caption).foregroundStyle(.secondary)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(job.photos) { p in
                            RoundedRectangle(cornerRadius: 8).fill(Theme.surfaceAlt)
                                .frame(width: 100, height: 100)
                                .overlay(Text(p.stage.rawValue.capitalized).font(.caption))
                        }
                    }
                }
            }
        }.cardStyle()
    }

    private var invoiceBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Invoice").font(.headline)
                Spacer()
                if let invoice = session.invoices.first(where: { $0.jobID == job.id }) {
                    Text(Currency.fmt(invoice.totalCents)).font(.headline).foregroundStyle(Theme.brandRed)
                }
            }
            if let invoice = session.invoices.first(where: { $0.jobID == job.id }) {
                NavigationLink(destination: InvoiceView(invoice: invoice)) {
                    HStack {
                        Image(systemName: "doc.text.fill").foregroundStyle(Theme.brandNavy)
                        Text("View invoice")
                        Spacer()
                        Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary)
                    }
                }
            } else {
                Text("No invoice yet — build one after work is complete.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }.cardStyle()
    }

    private var actionButtons: some View {
        VStack(spacing: 10) {
            if job.status != .completed {
                Button("Next status → \(nextStatus().displayName)") {
                    Task { await session.setStatus(nextStatus(), for: job) }
                }
                .primaryButtonStyle()
            }
            Button("Close out job") { showCheckout = true }
                .secondaryButtonStyle()

            // Offer maintenance agreement for customers who don't have one.
            if let cust = session.customer(job.customerID), cust.maintenancePlan == nil {
                Button {
                    showAgreement = true
                } label: {
                    Label("Offer maintenance agreement", systemImage: "shield.lefthalf.filled")
                }
                .secondaryButtonStyle()
            }
        }
    }

    private func nextStatus() -> JobStatus {
        switch job.status {
        case .pending:    return .assigned
        case .assigned:   return .inTransit
        case .inTransit:  return .onSite
        case .onSite:     return .inProgress
        case .inProgress: return .completed
        case .completed:  return .completed
        }
    }
}

// `Currency` helper moved to Design/Currency.swift
