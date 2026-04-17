//
//  EquipmentProfileView.swift
//
//  Equipment Intelligence screen — lists customer equipment with specs,
//  warranty, and the EPA 608 refrigerant log.
//

import SwiftUI

struct EquipmentProfileView: View {
    @EnvironmentObject var session: SessionStore
    @State private var showScanner = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Button {
                        showScanner = true
                    } label: {
                        HStack {
                            Image(systemName: "camera.viewfinder").font(.title3)
                            VStack(alignment: .leading) {
                                Text("Scan equipment tag").fontWeight(.semibold)
                                Text("OCR model / serial / refrigerant").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                        }
                        .padding(16)
                        .background(Theme.brandNavy.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusMd))
                    }
                    .buttonStyle(.plain)

                    Text("Equipment on file").font(.headline)
                    ForEach(session.customers) { cust in
                        let equip = session.equipmentByCustomer[cust.id] ?? []
                        if !equip.isEmpty {
                            Text(cust.name).font(.subheadline).fontWeight(.semibold)
                            ForEach(equip) { eq in
                                EquipmentRow(customer: cust, equipment: eq)
                            }
                        }
                    }
                }
                .padding(Theme.pad)
            }
            .navigationTitle("Equipment")
            .background(Theme.surface)
            .task { await session.refresh() }
            .sheet(isPresented: $showScanner) { TagScannerView() }
        }
    }
}

struct EquipmentRow: View {
    let customer: Customer
    let equipment: Equipment
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(equipment.brand + " · " + equipment.model).fontWeight(.semibold)
                Spacer()
                Text("\(equipment.tonnage, specifier: "%.1f") ton · SEER \(equipment.seer, specifier: "%.1f")")
                    .font(.caption).foregroundStyle(.secondary)
            }
            HStack {
                Label("S/N \(equipment.serial)", systemImage: "number")
                    .font(.caption).foregroundStyle(.secondary)
                Spacer()
                Label(equipment.refrigerantType, systemImage: "drop.fill")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }.cardStyle()
    }
}
