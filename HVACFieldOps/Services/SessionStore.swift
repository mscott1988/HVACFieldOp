//
//  SessionStore.swift
//
//  Single app-wide observable store. Holds the current user + a cache
//  of the data feature views read from. Real implementation would use
//  SwiftData / CoreData for offline persistence.
//

import Foundation
import SwiftUI

@MainActor
final class SessionStore: ObservableObject {
    @Published var currentUser: User?
    @Published var jobs: [Job] = []
    @Published var customers: [Customer] = []
    @Published var technicians: [Technician] = []
    @Published var invoices: [Invoice] = []
    @Published var equipmentByCustomer: [UUID: [Equipment]] = [:]
    @Published var isLoading = false
    @Published var errorMessage: String?

    let api: APIService

    init(api: APIService) { self.api = api }

    func login(email: String, password: String) async {
        isLoading = true
        defer { isLoading = false }
        do {
            let user = try await api.login(email: email, password: password)
            self.currentUser = user
            await refresh()
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    func logout() {
        currentUser = nil
        jobs = []
        customers = []
    }

    func refresh() async {
        guard let user = currentUser else { return }
        do {
            async let j = api.jobs(for: user)
            async let c = api.customers()
            async let t = api.technicians()
            async let i = api.invoices()
            self.jobs = try await j
            self.customers = try await c
            self.technicians = try await t
            self.invoices = try await i

            // Load equipment for each known customer (demo data; real impl
            // would paginate or load lazily on equipment-screen enter).
            var map: [UUID: [Equipment]] = [:]
            for cust in self.customers {
                map[cust.id] = (try? await api.equipment(for: cust.id)) ?? []
            }
            self.equipmentByCustomer = map
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    func setStatus(_ status: JobStatus, for job: Job) async {
        do {
            try await api.updateJobStatus(jobID: job.id, status: status)
            await refresh()
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    func toggleChecklistItem(jobID: UUID, itemID: UUID, completed: Bool) async {
        do {
            try await api.toggleChecklistItem(jobID: jobID, itemID: itemID, completed: completed)
            await refresh()
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    // Lookups
    func customer(_ id: UUID?) -> Customer? {
        guard let id else { return nil }
        return customers.first(where: { $0.id == id })
    }

    func technician(_ id: UUID?) -> Technician? {
        guard let id else { return nil }
        return technicians.first(where: { $0.id == id })
    }
}
