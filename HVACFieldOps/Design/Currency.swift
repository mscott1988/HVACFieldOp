import Foundation

/// Shared money formatting. Keep centralized so the same rounding and
/// locale behavior is used in invoices, line items, and dashboards.
enum Currency {
    static func fmt(_ cents: Int) -> String {
        let d = Double(cents) / 100
        return d.formatted(.currency(code: "USD"))
    }
}
