import Foundation

struct Invoice: Identifiable, Hashable, Codable {
    let id: UUID
    var jobID: UUID
    var customerID: UUID
    var lineItems: [LineItem]
    var taxRate: Double          // e.g. 0.0825
    var status: Status
    var createdAt: Date
    var paidAt: Date?
    var paymentMethod: PaymentMethod?
    var customerSignatureBase64: String?

    var subtotalCents: Int { lineItems.reduce(0) { $0 + $1.totalCents } }
    var taxCents: Int { Int(Double(subtotalCents) * taxRate) }
    var totalCents: Int { subtotalCents + taxCents }

    enum Status: String, Codable { case draft, sent, paid, voided }
    enum PaymentMethod: String, Codable, CaseIterable {
        case cash, check, card, applePay = "apple_pay"
    }
}

struct LineItem: Identifiable, Hashable, Codable {
    let id: UUID
    var description: String
    var quantity: Int
    var unitPriceCents: Int
    var totalCents: Int { quantity * unitPriceCents }
}
