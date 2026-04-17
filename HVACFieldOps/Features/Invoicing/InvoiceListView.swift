import SwiftUI

struct InvoiceListView: View {
    @EnvironmentObject var session: SessionStore

    var body: some View {
        NavigationStack {
            List(session.invoices) { inv in
                NavigationLink(destination: InvoiceView(invoice: inv)) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(session.customer(inv.customerID)?.name ?? "Customer")
                                .fontWeight(.semibold)
                            Text("Invoice \(String(inv.id.uuidString.prefix(8)))")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing) {
                            Text(Currency.fmt(inv.totalCents)).fontWeight(.bold)
                            Text(inv.status.rawValue.capitalized)
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Invoices")
            .task { await session.refresh() }
        }
    }
}
