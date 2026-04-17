//
//  Theme.swift
//  HVACFieldOps — Cowboys AC edition
//
//  Centralized design tokens. Colors map to named color assets so
//  we can re-skin per-tenant (Cowboys AC, next customer, etc.) without
//  recompiling feature code.
//

import SwiftUI

enum Theme {

    // MARK: Brand palette (from Cowboys AC logo: royal blue + red + Texas brown)
    static let brandNavy   = Color("BrandNavy")    // background / nav
    static let brandRed    = Color("AccentColor")  // primary accent (CTAs)
    static let brandTexas  = Color("BrandOrange")  // warm accent (Texas brown)
    static let ink         = Color.primary
    static let inkMuted    = Color.secondary
    static let surface     = Color(.systemBackground)
    static let surfaceAlt  = Color(.secondarySystemBackground)
    static let hairline    = Color(.separator)

    // MARK: Status colors — mirrors web app color-coded dispatch board
    static let statusAssigned    = Color.blue
    static let statusInTransit   = Color.orange
    static let statusOnSite      = Color.purple
    static let statusInProgress  = Color.yellow
    static let statusCompleted   = Color.green
    static let statusPending     = Color.gray
    static let statusEmergency   = Color.red

    // MARK: Radii / spacing
    static let radiusSm: CGFloat = 8
    static let radiusMd: CGFloat = 12
    static let radiusLg: CGFloat = 20
    static let pad: CGFloat      = 16
}

// MARK: - Reusable modifiers

extension View {
    func cardStyle() -> some View {
        self
            .padding(Theme.pad)
            .background(Theme.surfaceAlt)
            .clipShape(RoundedRectangle(cornerRadius: Theme.radiusMd))
    }

    func primaryButtonStyle() -> some View {
        self
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Theme.brandRed)
            .clipShape(RoundedRectangle(cornerRadius: Theme.radiusMd))
    }

    func secondaryButtonStyle() -> some View {
        self
            .font(.headline)
            .foregroundStyle(Theme.brandNavy)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Theme.brandNavy.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: Theme.radiusMd))
    }
}
