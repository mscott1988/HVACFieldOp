//
//  Job.swift
//
//  Mirrors terminology from cowboysacdashboard.com/fsmready — the web
//  app uses "Jobs" (not tickets / work orders), "Techs", "Dispatch".
//  Keep field names aligned so API mapping is 1:1 when we wire the
//  live backend.
//

import Foundation

struct Job: Identifiable, Hashable, Codable {
    let id: UUID
    var number: Int                 // e.g. 1001 — mirrors web app Job #1001
    var customerID: UUID
    var technicianID: UUID?
    var type: JobType
    var priority: Priority
    var status: JobStatus
    var address: String
    var scheduledAt: Date
    var notes: String
    var equipmentID: UUID?
    var timeline: [TimelineEvent]
    var checklist: [ChecklistItem]
    var photos: [JobPhoto]
    var invoiceID: UUID?
}

enum JobType: String, CaseIterable, Codable {
    case repairNoCool      = "Repair — No Cool Call"
    case preventiveMaint   = "Preventive Maintenance"
    case newInstall        = "New Install"
    case systemInspection  = "System Inspection"
    case filterChangeout   = "Filter Changeout"
    case refrigerantRech   = "Refrigerant Recharge"
}

enum Priority: String, CaseIterable, Codable {
    case normal, high, emergency
}

enum JobStatus: String, CaseIterable, Codable {
    case pending       // not yet assigned
    case assigned
    case inTransit     = "in_transit"
    case onSite        = "on_site"
    case inProgress    = "in_progress"
    case completed

    var displayName: String {
        switch self {
        case .pending:      return "Pending"
        case .assigned:     return "Assigned"
        case .inTransit:    return "In Transit"
        case .onSite:       return "On Site"
        case .inProgress:   return "In Progress"
        case .completed:    return "Completed"
        }
    }
}

struct TimelineEvent: Identifiable, Hashable, Codable {
    let id: UUID
    var kind: Kind
    var at: Date
    var note: String?

    enum Kind: String, Codable {
        case dispatched, enRoute = "en_route", onSite = "on_site",
             diagnosis, repairStarted = "repair_started",
             repairCompleted = "repair_completed", closedOut = "closed_out"
    }
}
