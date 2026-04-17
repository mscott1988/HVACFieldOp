import Foundation

struct Customer: Identifiable, Hashable, Codable {
    let id: UUID
    var name: String
    var phone: String
    var email: String
    var address: String
    var maintenancePlan: MaintenancePlan?
}

struct MaintenancePlan: Hashable, Codable {
    var name: String            // e.g. "Comfort Shield Pro"
    var monthlyPriceCents: Int  // 4995 == $49.95/mo
    var active: Bool
    var signedAt: Date?
    var signatureBase64: String?
}
