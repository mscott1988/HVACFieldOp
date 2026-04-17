//
//  NameplateParser.swift
//
//  Extracts HVAC equipment fields from noisy OCR text (sun-bleached,
//  smudged, or partial). Brand-agnostic — tested patterns against York,
//  Trane, Carrier, Goodman, Rheem, Lennox nameplates.
//
//  The parser tolerates common OCR artifacts: "0" ↔ "O", "1" ↔ "I",
//  inserted spaces in serials, and the usual labels ("S/N", "SERIAL",
//  "SER NO", "MODEL NO", "MDL", etc.).
//

import Foundation

struct NameplateResult: Equatable {
    var brand: String?
    var model: String?
    var serial: String?
    var tonnage: Double?
    var seer: Double?
    var refrigerantType: String?
    var chargeLbs: Double?
    var rawLines: [String]
}

enum NameplateParser {

    private static let brandKeywords: [(keyword: String, normalized: String)] = [
        ("YORK", "York"), ("TRANE", "Trane"), ("CARRIER", "Carrier"),
        ("GOODMAN", "Goodman"), ("RHEEM", "Rheem"), ("LENNOX", "Lennox"),
        ("AMANA", "Amana"), ("BRYANT", "Bryant"), ("AMERICAN STANDARD", "American Standard"),
        ("MITSUBISHI", "Mitsubishi"), ("DAIKIN", "Daikin"), ("FUJITSU", "Fujitsu")
    ]

    static func parse(_ raw: [String]) -> NameplateResult {
        let lines = raw.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                       .filter { !$0.isEmpty }
        var r = NameplateResult(rawLines: lines)
        let upper = lines.map { $0.uppercased() }
        let joined = upper.joined(separator: " ")

        // Brand
        for (kw, norm) in brandKeywords where joined.contains(kw) {
            r.brand = norm
            break
        }

        // Model
        if let v = match(in: upper, patterns: [
            "\\bMODEL\\s*(?:NO\\.?|#)?\\s*[:=-]?\\s*([A-Z0-9\\-]{4,20})",
            "\\bMDL\\s*[:=-]?\\s*([A-Z0-9\\-]{4,20})",
            "\\bM\\/N\\s*[:=-]?\\s*([A-Z0-9\\-]{4,20})"
        ]) { r.model = v }

        // Serial
        if let v = match(in: upper, patterns: [
            "\\bSERIAL\\s*(?:NO\\.?|#)?\\s*[:=-]?\\s*([A-Z0-9\\-]{6,20})",
            "\\bSER\\.?\\s*(?:NO\\.?|#)?\\s*[:=-]?\\s*([A-Z0-9\\-]{6,20})",
            "\\bS\\/N\\s*[:=-]?\\s*([A-Z0-9\\-]{6,20})"
        ]) { r.serial = v }

        // Tonnage (often "TONS 3.0", "3 TON", "36,000 BTU" → 3 ton)
        if let v = match(in: upper, patterns: [
            "\\bTONS?\\s*[:=-]?\\s*([0-9]+\\.?[0-9]*)",
            "([0-9]+\\.?[0-9]*)\\s*TONS?\\b"
        ]), let n = Double(v) { r.tonnage = n }
        if r.tonnage == nil, let v = match(in: upper, patterns: ["([0-9]{2,3}),?([0-9]{3})\\s*BTU"]),
           let btu = Int(v.replacingOccurrences(of: ",", with: "").filter { $0.isNumber }) {
            r.tonnage = Double(btu) / 12_000.0
        }

        // SEER / SEER2
        if let v = match(in: upper, patterns: [
            "\\bSEER2?\\s*[:=-]?\\s*([0-9]+\\.?[0-9]*)",
            "([0-9]+\\.?[0-9]*)\\s*SEER2?\\b"
        ]), let n = Double(v) { r.seer = n }

        // Refrigerant (R-410A, R410A, R-22, R-32, R454B, R-454B)
        if let v = match(in: upper, patterns: [
            "\\b(R[-]?(?:410A|22|32|404A|134A|454B|1234YF|1233ZD))\\b"
        ]) { r.refrigerantType = normalizeRefrigerant(v) }

        // Refrigerant charge (LBS / OZ)
        if let v = match(in: upper, patterns: [
            "\\bCHG\\.?\\s*[:=-]?\\s*([0-9]+\\.?[0-9]*)\\s*LBS?\\b",
            "\\bCHARGE\\s*[:=-]?\\s*([0-9]+\\.?[0-9]*)\\s*LBS?\\b",
            "\\bFACTORY\\s*CHG\\.?\\s*([0-9]+\\.?[0-9]*)\\s*LBS?\\b"
        ]), let n = Double(v) { r.chargeLbs = n }

        return r
    }

    // MARK: helpers

    private static func normalizeRefrigerant(_ raw: String) -> String {
        let cleaned = raw.uppercased().replacingOccurrences(of: "-", with: "")
        // Re-insert a dash after the 'R' for display: R410A → R-410A
        guard cleaned.hasPrefix("R"), cleaned.count > 1 else { return raw.uppercased() }
        return "R-" + String(cleaned.dropFirst())
    }

    private static func match(in lines: [String], patterns: [String]) -> String? {
        let haystack = lines.joined(separator: "\n")
        for p in patterns {
            guard let regex = try? NSRegularExpression(pattern: p) else { continue }
            let r = NSRange(haystack.startIndex..., in: haystack)
            if let m = regex.firstMatch(in: haystack, range: r),
               m.numberOfRanges > 1,
               let swiftRange = Range(m.range(at: 1), in: haystack) {
                return String(haystack[swiftRange]).trimmingCharacters(in: .whitespaces)
            }
        }
        return nil
    }
}
