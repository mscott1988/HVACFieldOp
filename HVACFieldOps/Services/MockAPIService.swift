//
//  MockAPIService.swift
//
//  In-memory store with realistic Cowboys AC demo data so the app
//  runs without a backend. First login with ANY email + password works.
//  Use email containing "dispatch" to get the dispatcher role.
//

import Foundation

@MainActor
final class MockAPIService: APIService {

    private var _customers:    [Customer]
    private var _technicians:  [Technician]
    private var _equipment:    [Equipment]
    private var _jobs:         [Job]
    private var _invoices:     [Invoice]

    init() {
        let seed = MockData.seed()
        self._customers   = seed.customers
        self._technicians = seed.technicians
        self._equipment   = seed.equipment
        self._jobs        = seed.jobs
        self._invoices    = seed.invoices
    }

    // MARK: Auth
    func login(email: String, password: String) async throws -> User {
        // Demo — any non-empty creds succeed
        guard !email.isEmpty, !password.isEmpty else {
            throw APIError.invalidCredentials
        }
        let role: UserRole = email.lowercased().contains("dispatch") ? .dispatcher : .technician
        return User(
            id: UUID(),
            name: email.components(separatedBy: "@").first?.capitalized ?? "Tech",
            email: email,
            role: role,
            technicianID: role == .technician ? _technicians.first?.id : nil
        )
    }

    // MARK: Jobs
    func jobs(for user: User) async throws -> [Job] {
        if user.role == .technician, let tid = user.technicianID {
            return _jobs.filter { $0.technicianID == tid }.sorted { $0.scheduledAt < $1.scheduledAt }
        }
        return _jobs.sorted { $0.scheduledAt < $1.scheduledAt }
    }

    func updateJobStatus(jobID: UUID, status: JobStatus) async throws {
        guard let idx = _jobs.firstIndex(where: { $0.id == jobID }) else {
            throw APIError.notFound
        }
        _jobs[idx].status = status
        _jobs[idx].timeline.append(
            TimelineEvent(id: UUID(), kind: Self.map(status), at: Date(), note: nil)
        )
    }

    private static func map(_ s: JobStatus) -> TimelineEvent.Kind {
        switch s {
        case .assigned:    return .dispatched
        case .inTransit:   return .enRoute
        case .onSite:      return .onSite
        case .inProgress:  return .repairStarted
        case .completed:   return .closedOut
        case .pending:     return .dispatched
        }
    }

    // MARK: Customers / equipment
    func customers() async throws -> [Customer] { _customers }
    func customer(_ id: UUID) async throws -> Customer? { _customers.first(where: { $0.id == id }) }
    func equipment(for customerID: UUID) async throws -> [Equipment] {
        _equipment.filter { $0.customerID == customerID }
    }

    // MARK: Techs
    func technicians() async throws -> [Technician] { _technicians }

    // MARK: Invoices
    func invoices() async throws -> [Invoice] { _invoices }
    func saveInvoice(_ invoice: Invoice) async throws {
        if let idx = _invoices.firstIndex(where: { $0.id == invoice.id }) {
            _invoices[idx] = invoice
        } else {
            _invoices.append(invoice)
        }
    }

    // MARK: Photos + checklist
    func savePhoto(_ photo: JobPhoto, data: Data) async throws {
        guard let idx = _jobs.firstIndex(where: { $0.id == photo.jobID }) else {
            throw APIError.notFound
        }
        _jobs[idx].photos.append(photo)
        // In a real impl we'd also persist `data` to the filesystem.
        _ = data
    }

    func toggleChecklistItem(jobID: UUID, itemID: UUID, completed: Bool) async throws {
        guard let j = _jobs.firstIndex(where: { $0.id == jobID }),
              let i = _jobs[j].checklist.firstIndex(where: { $0.id == itemID }) else {
            throw APIError.notFound
        }
        _jobs[j].checklist[i].completed = completed
        _jobs[j].checklist[i].completedAt = completed ? Date() : nil
    }
}

enum APIError: Error, LocalizedError {
    case invalidCredentials, notFound, network

    var errorDescription: String? {
        switch self {
        case .invalidCredentials: return "Invalid credentials"
        case .notFound:           return "Not found"
        case .network:            return "Network error"
        }
    }
}
