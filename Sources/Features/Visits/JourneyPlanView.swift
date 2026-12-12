import SwiftUI

struct JourneyPlanView: View {
    @EnvironmentObject var appState: AppState
    @ObservedObject var repo = LocalDataRepository.shared
    @State private var searchText = ""
    
    var filteredCustomers: [Customer] {
        if searchText.isEmpty { return repo.customers }
        return repo.customers.filter {
            $0.nameAr.localizedCaseInsensitiveContains(searchText) ||
            $0.nameEn.localizedCaseInsensitiveContains(searchText) ||
            $0.sapCustomerCode.contains(searchText)
        }
    }
    
    var body: some View {
        NavigationStack {
            List(filteredCustomers) { customer in
                NavigationLink(destination: CustomerVisitStepperView(customer: customer)) {
                    HStack(spacing: 12) {
                        Circle()
                            .fill(customer.visitStatus == .visited ? Color.green : Color.brandPrimary)
                            .frame(width: 10, height: 10)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(appState.isArabic ? customer.nameAr : customer.nameEn)
                                    .font(.headline)
                                if customer.isGoldenCustomer {
                                    Image(systemName: "star.fill")
                                        .font(.caption)
                                        .foregroundColor(.yellow)
                                }
                            }
                            Text(appState.isArabic ? customer.addressAr : customer.addressEn)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            
                            HStack(spacing: 12) {
                                Text("SAP: \(customer.sapCustomerCode)")
                                    .font(.caption2.monospaced())
                                    .foregroundStyle(.secondary)
                                Text(appState.isArabic ? "المديونية: \(String(format: "%.0f", customer.currentDebt)) ج" : "Debt: \(String(format: "%.0f", customer.currentDebt))")
                                    .font(.caption2.bold())
                                    .foregroundColor(customer.currentDebt > (customer.creditLimit * 0.8) ? .red : .secondary)
                            }
                        }
                        Spacer()
                        Text(customer.visitStatus == .visited ? (appState.isArabic ? "تمت" : "Done") : "#\(customer.visitSequence)")
                            .font(.caption.bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(customer.visitStatus == .visited ? Color.green.opacity(0.15) : Color.secondary.opacity(0.12))
                            .foregroundColor(customer.visitStatus == .visited ? .green : .secondary)
                            .clipShape(Capsule())
                    }
                    .padding(.vertical, 4)
                }
            }
            .searchable(text: $searchText, prompt: appState.isArabic ? "بحث باسم العميل أو الكود" : "Search customer name or SAP code")
            .navigationTitle(appState.isArabic ? "خط السير اليومي" : "Daily Journey Plan")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    SyncStatusPill()
                }
            }
        }
    }
}
