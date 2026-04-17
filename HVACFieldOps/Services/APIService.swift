//
//  APIService.swift
//
//  Protocol so views depend on an interface, not a concrete backend.
//  Swap MockAPIService for LiveAPIService (hitting cowboysacdashboard.com/fsmready)
//  without touching any SwiftUI code.
//

import Foundation

protocol APIService {
    // Auth
    func login(email: String, password: String) async throws -> User

    // Jobs / dispatch
    func jobs(for user: User) async throws -> [Job]
    func updateJobStatus(jobID: UUID, status: JobStatus) async throws

    // Customers / equipment
    func customers() async throws -> [Customer]
    func customer(_ id: UUID) async throws -> Customer?
    func equipment(for customerID: UUID) async throws -> [Equipment]

    // Technicians
    func technicians() async throws -> [Technician]

    // Invoices
    func invoices() async throws -> [Invoice]
    func saveInvoice(_ invoice: Invoice) async throws

    // Photos / checklist
    func savePhoto(_ photo: JobPhoto, data: Data) async throws
    func toggleChecklistItem(jobID: UUID, itemID: UUID, completed: Bool) async throws
}
