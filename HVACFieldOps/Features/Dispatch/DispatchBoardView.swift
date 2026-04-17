//
//  DispatchBoardView.swift
//
//  Adaptive Dispatch Board:
//    • iPhone / compact width → stacked status sections (scrollable).
//    • iPad / regular width    → true Kanban: six horizontal columns,
//      drag a job card between columns to change its status.
//
//  Matches the web app's "Dispatch Board" layout. Color-coded pills
//  mirror the status palette ("Assigned / In-Transit / On-Site /
//  In-Progress / Completed / Pending").
//

import SwiftUI
import Foundation

struct DispatchBoardView: View {
    @EnvironmentObject var session: SessionStore
    @Environment(\.horizontalSizeClass) private var hSize

    private var columns: [JobStatus] {
        [.pending, .assigned, .inTransit, .onSite, .inProgress, .completed]
    }

    var body: some View {
        NavigationStack {
            Group {
                if hSize == .regular {
                    kanban
                } else {
                    stacked
                }
            }
            .navigationTitle("Dispatch")
            .background(Theme.surface)
            .refreshable { await session.refresh() }
            .task { await session.refresh() }
            .navigationDestination(for: Job.self) { JobDetailView(job: $0) }
        }
    }

    // MARK: - iPhone layout

    private var stacked: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                summary
                ForEach(columns, id: \.self) { status in
                    let items = session.jobs.filter { $0.status == status }
                    if !items.isEmpty {
                        section(status: status, jobs: items)
                    }
                }
            }
            .padding(.horizontal, Theme.pad)
            .padding(.top, 8)
        }
    }

    private func section(status: JobStatus, jobs: [Job]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Circle().fill(color(for: status)).frame(width: 10, height: 10)
                Text(status.displayName).font(.headline)
                Text("\(jobs.count)").font(.caption).foregroundStyle(.secondary)
                Spacer()
            }
            ForEach(jobs) { job in
                NavigationLink(value: job) { DispatchCard(job: job) }
                    .buttonStyle(.plain)
                    .draggable(job)
            }
        }
    }

    // MARK: - iPad kanban

    private var kanban: some View {
        VStack(alignment: .leading, spacing: 12) {
            summary.padding([.horizontal, .top], Theme.pad)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 12) {
                    ForEach(columns, id: \.self) { status in
                        KanbanColumn(status: status, color: color(for: status))
                    }
                }
                .padding(.horizontal, Theme.pad)
                .padding(.bottom, Theme.pad)
            }
        }
    }

    // MARK: - Summary cards

    private var summary: some View {
        HStack(spacing: 12) {
            stat("Open",      count: session.jobs.filter { $0.status != .completed }.count, tint: Theme.brandNavy)
            stat("Emergency", count: session.jobs.filter { $0.priority == .emergency && $0.status != .completed }.count, tint: Theme.statusEmergency)
            stat("Today",     count: session.jobs.filter { Calendar.current.isDateInToday($0.scheduledAt) }.count, tint: Theme.brandRed)
        }
    }

    private func stat(_ label: String, count: Int, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(count)").font(.system(size: 28, weight: .black))
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(tint.opacity(0.1))
        .overlay(alignment: .leading) { Rectangle().fill(tint).frame(width: 4) }
        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusMd))
    }

    fileprivate func color(for s: JobStatus) -> Color {
        switch s {
        case .pending:    return Theme.statusPending
        case .assigned:   return Theme.statusAssigned
        case .inTransit:  return Theme.statusInTransit
        case .onSite:     return Theme.statusOnSite
        case .inProgress: return Theme.statusInProgress
        case .completed:  return Theme.statusCompleted
        }
    }
}

// MARK: - Kanban column

struct KanbanColumn: View {
    let status: JobStatus
    let color: Color

    @EnvironmentObject var session: SessionStore
    @State private var isTargeted = false

    private var jobs: [Job] {
        session.jobs.filter { $0.status == status }.sorted { $0.scheduledAt < $1.scheduledAt }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Circle().fill(color).frame(width: 10, height: 10)
                Text(status.displayName).font(.headline)
                Text("\(jobs.count)").font(.caption).foregroundStyle(.secondary)
                Spacer()
            }
            .padding(.bottom, 4)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 10) {
                    ForEach(jobs) { job in
                        NavigationLink(value: job) { DispatchCard(job: job) }
                            .buttonStyle(.plain)
                            .draggable(job)
                    }
                    if jobs.isEmpty {
                        Text("No jobs")
                            .font(.caption).foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, minHeight: 80)
                    }
                }
            }
        }
        .padding(10)
        .frame(width: 260)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(
            RoundedRectangle(cornerRadius: Theme.radiusMd)
                .fill(Theme.surfaceAlt)
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.radiusMd)
                        .stroke(isTargeted ? color : Color.clear, lineWidth: 2)
                )
        )
        .dropDestination(for: Job.self) { droppedJobs, _ in
            guard let job = droppedJobs.first, job.status != status else { return false }
            Task { await session.setStatus(status, for: job) }
            return true
        } isTargeted: { isTargeted = $0 }
    }
}

// MARK: - Card

struct DispatchCard: View {
    let job: Job
    @EnvironmentObject var session: SessionStore

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text("Job #\(job.number)")
                        .font(.subheadline).fontWeight(.bold)
                    if job.priority == .emergency {
                        Text("EMERGENCY")
                            .font(.caption2).fontWeight(.bold)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(Theme.statusEmergency)
                            .clipShape(Capsule())
                    }
                }
                Text(session.customer(job.customerID)?.name ?? "Customer")
                    .font(.subheadline)
                Text(job.type.rawValue)
                    .font(.caption).foregroundStyle(.secondary)
                Text(job.address)
                    .font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                if let tech = session.technician(job.technicianID) {
                    Label(tech.name, systemImage: "person.fill")
                        .font(.caption2).foregroundStyle(Theme.brandNavy)
                }
            }
            Spacer()
            VStack(alignment: .trailing) {
                Text(job.scheduledAt, format: .dateTime.hour().minute())
                    .font(.caption).foregroundStyle(.secondary)
                Image(systemName: "chevron.right")
                    .font(.caption).foregroundStyle(.tertiary)
            }
        }
        .padding(Theme.pad)
        .background(Theme.surface)
        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusMd))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.radiusMd)
                .stroke(Theme.hairline.opacity(0.5), lineWidth: 1)
        )
    }
}
