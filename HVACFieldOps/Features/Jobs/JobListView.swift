//
//  JobListView.swift
//
//  Tech-facing job list. Shows "My Jobs" for today, sorted by schedule.
//  On dispatcher role, falls back to all jobs.
//

import SwiftUI

struct JobListView: View {
    @EnvironmentObject var session: SessionStore

    var body: some View {
        NavigationStack {
            List {
                if !active.isEmpty {
                    Section("Active") {
                        ForEach(active) { row(for: $0) }
                    }
                }
                if !upcoming.isEmpty {
                    Section("Upcoming") {
                        ForEach(upcoming) { row(for: $0) }
                    }
                }
                if !completed.isEmpty {
                    Section("Completed") {
                        ForEach(completed) { row(for: $0) }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("My Jobs")
            .refreshable { await session.refresh() }
            .task { await session.refresh() }
            .navigationDestination(for: Job.self) { JobDetailView(job: $0) }
        }
    }

    private var active:    [Job] { session.jobs.filter { [.inTransit, .onSite, .inProgress].contains($0.status) } }
    private var upcoming:  [Job] { session.jobs.filter { [.pending, .assigned].contains($0.status) } }
    private var completed: [Job] { session.jobs.filter { $0.status == .completed } }

    private func row(for job: Job) -> some View {
        NavigationLink(value: job) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text("#\(job.number)").font(.subheadline).fontWeight(.bold)
                        Text(job.type.rawValue).font(.subheadline)
                    }
                    Text(session.customer(job.customerID)?.name ?? "Customer")
                        .font(.caption).foregroundStyle(.secondary)
                    Text(job.address)
                        .font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                }
                Spacer()
                StatusPill(status: job.status)
            }
        }
    }
}

struct StatusPill: View {
    let status: JobStatus
    var body: some View {
        Text(status.displayName)
            .font(.caption2).fontWeight(.semibold)
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(tint.opacity(0.15))
            .foregroundStyle(tint)
            .clipShape(Capsule())
    }
    private var tint: Color {
        switch status {
        case .pending:    return Theme.statusPending
        case .assigned:   return Theme.statusAssigned
        case .inTransit:  return Theme.statusInTransit
        case .onSite:     return Theme.statusOnSite
        case .inProgress: return Theme.statusInProgress
        case .completed:  return Theme.statusCompleted
        }
    }
}
