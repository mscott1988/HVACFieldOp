import Foundation

// Enforced closeout checklist — web app calls this the "Forced Completion
// Protocol." No checklist item may be skipped before closing the job.
struct ChecklistItem: Identifiable, Hashable, Codable {
    let id: UUID
    var title: String
    var required: Bool
    var completed: Bool
    var completedAt: Date?
}

struct JobPhoto: Identifiable, Hashable, Codable {
    let id: UUID
    var jobID: UUID
    var stage: Stage
    var capturedAt: Date
    var lat: Double?
    var lng: Double?
    var filename: String    // relative path in app documents dir

    enum Stage: String, Codable, CaseIterable { case before, during, after }
}
