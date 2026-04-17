import Foundation

// Equipment profile — mirrors HFO web app's Equipment Intelligence screen.
// Field names line up with what the OCR nameplate scanner extracts.
struct Equipment: Identifiable, Hashable, Codable {
    let id: UUID
    var customerID: UUID
    var brand: String            // York, Trane, Carrier...
    var model: String
    var serial: String
    var tonnage: Double
    var seer: Double
    var refrigerantType: String  // R-410A, R-32, R-22, ...
    var chargeLbs: Double
    var installDate: Date?
    var warrantyExpires: Date?
    var lastServiced: Date?
    var epaLog: [EPALogEntry]
}

// EPA Section 608 log entry — required for refrigerant work.
struct EPALogEntry: Identifiable, Hashable, Codable {
    let id: UUID
    var at: Date
    var technicianID: UUID
    var certLevel: EPACert
    var action: Action
    var pounds: Double
    var notes: String?

    enum Action: String, Codable {
        case charged, recovered, leakChecked = "leak_checked", disposed
    }
}
