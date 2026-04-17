import Foundation
import CoreLocation

struct Technician: Identifiable, Hashable, Codable {
    let id: UUID
    var name: String
    var phone: String
    var epaCertification: EPACert    // 608 cert level — gates refrigerant jobs
    var isActive: Bool
    var currentLat: Double?
    var currentLng: Double?

    var currentLocation: CLLocationCoordinate2D? {
        guard let lat = currentLat, let lng = currentLng else { return nil }
        return CLLocationCoordinate2D(latitude: lat, longitude: lng)
    }
}

enum EPACert: String, CaseIterable, Codable {
    case none           // no EPA 608
    case type1          // small appliances
    case type2          // high-pressure
    case type3          // low-pressure
    case universal      // all of the above

    var canTouchRefrigerant: Bool { self != .none }
}

enum UserRole: String, Codable {
    case technician
    case dispatcher
    case owner
}

struct User: Identifiable, Hashable, Codable {
    let id: UUID
    var name: String
    var email: String
    var role: UserRole
    var technicianID: UUID?   // populated if role == .technician
}
