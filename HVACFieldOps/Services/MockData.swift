//
//  MockData.swift
//
//  Seed data for the Cowboys AC demo. Realistic Texas customer names
//  and job types so the first demo feels tailored to them.
//

import Foundation

enum MockData {
    struct Seed {
        let customers: [Customer]
        let technicians: [Technician]
        let equipment: [Equipment]
        let jobs: [Job]
        let invoices: [Invoice]
    }

    static func seed() -> Seed {
        let now = Date()

        // Technicians
        let t1 = Technician(id: UUID(), name: "Marcus Reyes",   phone: "214-555-0131", epaCertification: .universal, isActive: true, currentLat: 32.9, currentLng: -96.8)
        let t2 = Technician(id: UUID(), name: "Dale Whitaker",  phone: "214-555-0144", epaCertification: .type2,     isActive: true, currentLat: 33.02, currentLng: -96.9)
        let t3 = Technician(id: UUID(), name: "Kayla Simmons",  phone: "214-555-0187", epaCertification: .universal, isActive: true, currentLat: 32.78, currentLng: -96.81)
        let t4 = Technician(id: UUID(), name: "Jorge Benavides", phone: "214-555-0199", epaCertification: .type1,    isActive: true, currentLat: 32.85, currentLng: -96.75)

        // Customers
        let c1 = Customer(id: UUID(), name: "Landry Residence",   phone: "972-555-0104", email: "landry@example.com",   address: "412 Cottonwood Ln, Plano, TX",   maintenancePlan: MaintenancePlan(name: "Comfort Shield Pro", monthlyPriceCents: 4995, active: true, signedAt: now.addingTimeInterval(-86_400*30), signatureBase64: nil))
        let c2 = Customer(id: UUID(), name: "Stockyards Grill",   phone: "817-555-0155", email: "ops@stockyards.example", address: "801 E Exchange Ave, Fort Worth, TX", maintenancePlan: nil)
        let c3 = Customer(id: UUID(), name: "Mesquite Apartments", phone: "469-555-0179", email: "maint@mesquiteapts.example", address: "2200 Gus Thomasson Rd, Mesquite, TX", maintenancePlan: MaintenancePlan(name: "Comfort Shield Pro", monthlyPriceCents: 4995, active: true, signedAt: now.addingTimeInterval(-86_400*120), signatureBase64: nil))
        let c4 = Customer(id: UUID(), name: "Vasquez Residence",  phone: "214-555-0162", email: "jvasquez@example.com",  address: "10 Oak Hollow Dr, Irving, TX", maintenancePlan: nil)

        // Equipment
        let e1 = Equipment(id: UUID(), customerID: c1.id, brand: "York", model: "YXV60B21S", serial: "YK-9182-4471", tonnage: 5.0, seer: 20.0, refrigerantType: "R-410A", chargeLbs: 9.2, installDate: now.addingTimeInterval(-86_400*900), warrantyExpires: now.addingTimeInterval(86_400*830), lastServiced: now.addingTimeInterval(-86_400*92), epaLog: [])
        let e2 = Equipment(id: UUID(), customerID: c2.id, brand: "Trane", model: "XR16",     serial: "TR-0022-8841", tonnage: 7.5, seer: 16.5, refrigerantType: "R-410A", chargeLbs: 12.4, installDate: now.addingTimeInterval(-86_400*1400), warrantyExpires: nil, lastServiced: now.addingTimeInterval(-86_400*45), epaLog: [])
        let e3 = Equipment(id: UUID(), customerID: c3.id, brand: "Carrier", model: "24ACC6", serial: "CR-7712-9902", tonnage: 3.0, seer: 15.0, refrigerantType: "R-410A", chargeLbs: 6.1, installDate: now.addingTimeInterval(-86_400*2100), warrantyExpires: nil, lastServiced: now.addingTimeInterval(-86_400*360), epaLog: [])
        let e4 = Equipment(id: UUID(), customerID: c4.id, brand: "Goodman", model: "GSXC18", serial: "GD-4491-0117", tonnage: 4.0, seer: 18.0, refrigerantType: "R-32",   chargeLbs: 7.8, installDate: now.addingTimeInterval(-86_400*220), warrantyExpires: now.addingTimeInterval(86_400*3500), lastServiced: nil, epaLog: [])

        // Standard HVAC closeout checklist — mirrors the "forced completion" protocol.
        func checklist() -> [ChecklistItem] {
            [
                ChecklistItem(id: UUID(), title: "Before photos captured", required: true, completed: false, completedAt: nil),
                ChecklistItem(id: UUID(), title: "Equipment serial verified", required: true, completed: false, completedAt: nil),
                ChecklistItem(id: UUID(), title: "Diagnosis logged", required: true, completed: false, completedAt: nil),
                ChecklistItem(id: UUID(), title: "Refrigerant checked / EPA logged", required: true, completed: false, completedAt: nil),
                ChecklistItem(id: UUID(), title: "Repair / service completed", required: true, completed: false, completedAt: nil),
                ChecklistItem(id: UUID(), title: "After photos captured", required: true, completed: false, completedAt: nil),
                ChecklistItem(id: UUID(), title: "Customer walk-through", required: true, completed: false, completedAt: nil),
                ChecklistItem(id: UUID(), title: "Customer signature on invoice", required: true, completed: false, completedAt: nil)
            ]
        }

        // Jobs (Cowboys AC-style schedule for today)
        let j1 = Job(id: UUID(), number: 1001, customerID: c1.id, technicianID: t1.id, type: .repairNoCool, priority: .emergency, status: .inProgress,
                     address: c1.address, scheduledAt: now.addingTimeInterval(-3600),
                     notes: "Upstairs unit not cooling, ~91F inside.", equipmentID: e1.id,
                     timeline: [
                        TimelineEvent(id: UUID(), kind: .dispatched,     at: now.addingTimeInterval(-7200), note: nil),
                        TimelineEvent(id: UUID(), kind: .enRoute,        at: now.addingTimeInterval(-5400), note: "ETA 14 min"),
                        TimelineEvent(id: UUID(), kind: .onSite,         at: now.addingTimeInterval(-4500), note: nil),
                        TimelineEvent(id: UUID(), kind: .diagnosis,      at: now.addingTimeInterval(-3900), note: "Low charge, suspect leak"),
                        TimelineEvent(id: UUID(), kind: .repairStarted,  at: now.addingTimeInterval(-3600), note: nil)
                     ],
                     checklist: checklist(), photos: [], invoiceID: nil)

        let j2 = Job(id: UUID(), number: 1002, customerID: c2.id, technicianID: t2.id, type: .preventiveMaint, priority: .normal, status: .assigned,
                     address: c2.address, scheduledAt: now.addingTimeInterval(3600),
                     notes: "Seasonal PM — rooftop units x3.", equipmentID: e2.id,
                     timeline: [TimelineEvent(id: UUID(), kind: .dispatched, at: now.addingTimeInterval(-1800), note: nil)],
                     checklist: checklist(), photos: [], invoiceID: nil)

        let j3 = Job(id: UUID(), number: 1003, customerID: c3.id, technicianID: t3.id, type: .filterChangeout, priority: .normal, status: .inTransit,
                     address: c3.address, scheduledAt: now.addingTimeInterval(1800),
                     notes: "40 unit complex — MERV 11 filters in the truck.", equipmentID: e3.id,
                     timeline: [
                        TimelineEvent(id: UUID(), kind: .dispatched, at: now.addingTimeInterval(-2400), note: nil),
                        TimelineEvent(id: UUID(), kind: .enRoute,    at: now.addingTimeInterval(-600),  note: "ETA 22 min")
                     ],
                     checklist: checklist(), photos: [], invoiceID: nil)

        let j4 = Job(id: UUID(), number: 1004, customerID: c4.id, technicianID: nil, type: .newInstall, priority: .high, status: .pending,
                     address: c4.address, scheduledAt: now.addingTimeInterval(86_400),
                     notes: "Quote accepted: 4-ton variable-speed. Crane needed.", equipmentID: e4.id,
                     timeline: [], checklist: checklist(), photos: [], invoiceID: nil)

        let j5 = Job(id: UUID(), number: 1005, customerID: c2.id, technicianID: t4.id, type: .systemInspection, priority: .normal, status: .completed,
                     address: c2.address, scheduledAt: now.addingTimeInterval(-86_400),
                     notes: "Pre-season inspection completed — all green.", equipmentID: e2.id,
                     timeline: [
                        TimelineEvent(id: UUID(), kind: .dispatched,       at: now.addingTimeInterval(-90_000), note: nil),
                        TimelineEvent(id: UUID(), kind: .closedOut,        at: now.addingTimeInterval(-82_000), note: nil)
                     ],
                     checklist: checklist().map { var ci = $0; ci.completed = true; ci.completedAt = now.addingTimeInterval(-83_000); return ci },
                     photos: [], invoiceID: nil)

        // Invoice for the in-progress Landry job (matches web demo's $485.00 example)
        let inv1 = Invoice(
            id: UUID(), jobID: j1.id, customerID: c1.id,
            lineItems: [
                LineItem(id: UUID(), description: "Diagnostic service call",          quantity: 1, unitPriceCents: 8_900),
                LineItem(id: UUID(), description: "R-410A refrigerant (2 lbs)",        quantity: 2, unitPriceCents: 7_500),
                LineItem(id: UUID(), description: "Leak seal + UV dye",                quantity: 1, unitPriceCents: 14_500),
                LineItem(id: UUID(), description: "Labor — repair (1.5 hr)",            quantity: 1, unitPriceCents: 19_500)
            ],
            taxRate: 0.0825, status: .draft, createdAt: now, paidAt: nil, paymentMethod: nil, customerSignatureBase64: nil
        )

        return Seed(
            customers:   [c1, c2, c3, c4],
            technicians: [t1, t2, t3, t4],
            equipment:   [e1, e2, e3, e4],
            jobs:        [j1, j2, j3, j4, j5],
            invoices:    [inv1]
        )
    }
}
