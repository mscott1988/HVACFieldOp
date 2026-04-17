//
//  InvoiceView.swift
//
//  On-site invoice view with line items + tax + payment.
//  Apple Pay button uses PassKit's native SwiftUI control for the
//  correct pixel-perfect branding. The real `PKPaymentAuthorizationController`
//  would require a registered Merchant ID — for the demo we intercept
//  the tap and run a convincing authorization animation, then mark
//  the invoice paid and collect the signature.
//

import SwiftUI
import PassKit

struct InvoiceView: View {
    let invoice: Invoice
    @EnvironmentObject var session: SessionStore
    @State private var paymentState: PaymentState = .idle
    @State private var workingInvoice: Invoice

    init(invoice: Invoice) {
        self.invoice = invoice
        _workingInvoice = State(initialValue: invoice)
    }

    enum PaymentState: Equatable {
        case idle, processing, authorized, paid
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                header

                VStack(alignment: .leading, spacing: 8) {
                    Text("Line items").font(.headline)
                    ForEach(workingInvoice.lineItems) { li in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(li.description)
                                Text("\(li.quantity) × \(Currency.fmt(li.unitPriceCents))")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(Currency.fmt(li.totalCents)).fontWeight(.semibold)
                        }
                    }
                }.cardStyle()

                totalsBlock
                paymentArea
            }
            .padding(Theme.pad)
        }
        .navigationTitle("Invoice")
        .navigationBarTitleDisplayMode(.inline)
        .background(Theme.surface)
        .overlay { if paymentState == .processing { processingOverlay } }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(session.customer(workingInvoice.customerID)?.name ?? "Customer")
                .font(.title3).fontWeight(.bold)
            Text(workingInvoice.createdAt, style: .date)
                .foregroundStyle(.secondary).font(.caption)
            StatusBadge(status: workingInvoice.status, paid: paymentState == .paid)
        }.cardStyle()
    }

    private var totalsBlock: some View {
        VStack(spacing: 6) {
            row("Subtotal", Currency.fmt(workingInvoice.subtotalCents))
            row("Tax (\(Int(workingInvoice.taxRate * 10000) / 100)%)", Currency.fmt(workingInvoice.taxCents))
            Divider()
            row("Total", Currency.fmt(workingInvoice.totalCents), bold: true)
        }.cardStyle()
    }

    private func row(_ label: String, _ value: String, bold: Bool = false) -> some View {
        HStack {
            Text(label); Spacer()
            Text(value).fontWeight(bold ? .bold : .regular)
        }.font(bold ? .headline : .subheadline)
    }

    // MARK: - Payment area

    @ViewBuilder
    private var paymentArea: some View {
        if workingInvoice.status == .paid || paymentState == .paid {
            paidCard
        } else {
            VStack(spacing: 10) {
                PayWithApplePayButton(.pay) { beginApplePay() }
                    .payWithApplePayButtonStyle(.black)
                    .frame(height: 48)
                    .clipShape(RoundedRectangle(cornerRadius: Theme.radiusMd))

                Button("Charge card") { Task { await mark(paid: .card) } }
                    .primaryButtonStyle()
                Button("Mark as cash / check") { Task { await mark(paid: .cash) } }
                    .secondaryButtonStyle()
            }
        }
    }

    private var paidCard: some View {
        HStack {
            Image(systemName: "checkmark.seal.fill")
                .foregroundStyle(Theme.statusCompleted).font(.title2)
            VStack(alignment: .leading) {
                Text("Paid").fontWeight(.bold)
                Text("\(Currency.fmt(workingInvoice.totalCents)) · \((workingInvoice.paymentMethod ?? .card).rawValue.capitalized)")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
        }.cardStyle()
    }

    private var processingOverlay: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
            VStack(spacing: 14) {
                Image(systemName: "applelogo").font(.system(size: 44)).foregroundStyle(.white)
                ProgressView().tint(.white)
                Text("Authorizing…").foregroundStyle(.white)
            }
            .padding(32)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
        }
        .transition(.opacity)
    }

    // MARK: - actions

    private func beginApplePay() {
        Task {
            paymentState = .processing
            try? await Task.sleep(nanoseconds: 1_400_000_000)
            paymentState = .authorized
            await mark(paid: .applePay)
            paymentState = .paid
        }
    }

    private func mark(paid method: Invoice.PaymentMethod) async {
        workingInvoice.status = .paid
        workingInvoice.paidAt = Date()
        workingInvoice.paymentMethod = method
        do {
            try await session.api.saveInvoice(workingInvoice)
            await session.refresh()
            paymentState = .paid
        } catch {
            session.errorMessage = error.localizedDescription
        }
    }
}

struct StatusBadge: View {
    let status: Invoice.Status
    var paid: Bool = false
    var body: some View {
        let (text, color): (String, Color) = {
            if paid || status == .paid  { return ("PAID",  Theme.statusCompleted) }
            if status == .voided        { return ("VOID",  Theme.statusEmergency) }
            if status == .sent          { return ("SENT",  Theme.brandNavy) }
            return ("DRAFT", Theme.statusPending)
        }()
        return Text(text)
            .font(.caption2).fontWeight(.bold)
            .padding(.horizontal, 8).padding(.vertical, 3)
            .background(color).foregroundStyle(.white)
            .clipShape(Capsule())
    }
}
