import SwiftUI

struct VanInventoryView: View {
    @EnvironmentObject var appState: AppState
    @ObservedObject var repo = LocalDataRepository.shared
    @State private var showLoadRequest = false
    
    var body: some View {
        NavigationStack {
            List(repo.vanStock) { item in
                VStack(alignment: .leading, spacing: 6) {
                    Text(appState.isArabic ? item.nameAr : item.nameEn)
                        .font(.headline)
                    
                    HStack {
                        StockBadge(label: appState.isArabic ? "افتتاح" : "Open", val: item.openingCases, color: .secondary)
                        StockBadge(label: appState.isArabic ? "تحميل" : "Load", val: item.loadedCases, color: .blue)
                        StockBadge(label: appState.isArabic ? "مباع" : "Sold", val: item.soldCases, color: .orange)
                        StockBadge(label: appState.isArabic ? "حالي" : "Avail", val: item.currentAvailableCases, color: .green)
                    }
                }
                .padding(.vertical, 4)
            }
            .navigationTitle(appState.isArabic ? "رصيد السيارة" : "Van Stock Ledger")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showLoadRequest = true
                    } label: {
                        Label(appState.isArabic ? "طلب تحميل" : "Load Req", systemImage: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showLoadRequest) {
                VanLoadRequestView()
            }
        }
    }
}

struct StockBadge: View {
    let label: String
    let val: Double
    let color: Color
    
    var body: some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text("\(Int(val)) CS")
                .font(.caption.bold().monospacedDigit())
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 4)
        .background(color.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}

struct VanLoadRequestView: View {
    @EnvironmentObject var appState: AppState
    @ObservedObject var repo = LocalDataRepository.shared
    @Environment(\.dismiss) var dismiss
    @State private var requestedCases: [String: Double] = [:]
    
    var body: some View {
        NavigationStack {
            List(repo.materials) { mat in
                let qty = requestedCases[mat.sapMaterialCode] ?? 0
                HStack {
                    VStack(alignment: .leading) {
                        Text(appState.isArabic ? mat.nameAr : mat.nameEn)
                            .font(.subheadline.bold())
                        Text(mat.sapMaterialCode)
                            .font(.caption2.monospaced())
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Stepper("\(Int(qty)) CS", value: Binding(
                        get: { requestedCases[mat.sapMaterialCode] ?? 0 },
                        set: { requestedCases[mat.sapMaterialCode] = $0 }
                    ), in: 0...500, step: 5)
                    .fixedSize()
                }
            }
            .navigationTitle(appState.isArabic ? "طلب تحميل (RT01)" : "Van Load Request")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(appState.isArabic ? "إرسال لـ SAP" : "Submit") {
                        let pairs = repo.materials.compactMap { mat -> (Material, Double)? in
                            guard let q = requestedCases[mat.sapMaterialCode], q > 0 else { return nil }
                            return (mat, q)
                        }
                        repo.requestVanLoad(items: pairs)
                        appState.refreshPendingCount()
                        dismiss()
                    }
                }
            }
        }
    }
}

struct PreSalesOrderTrackerView: View {
    @EnvironmentObject var appState: AppState
    @ObservedObject var repo = LocalDataRepository.shared
    
    var body: some View {
        NavigationStack {
            List(repo.salesDocuments.filter { $0.docType == .preSalesOrder }) { order in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(order.customerNameAr)
                            .font(.headline)
                        Spacer()
                        Text(order.sapDocNumber ?? (appState.isArabic ? "قيد الرفع" : "Pending SAP"))
                            .font(.caption.bold().monospaced())
                            .foregroundColor(order.syncStatus == .synced ? .green : .orange)
                    }
                    Text(String(format: "%.2f EGP • %d Items", order.grandTotal, order.items.count))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle(appState.isArabic ? "أوامر البيع (PS01)" : "SAP Sales Orders")
        }
    }
}

struct SyncAndReportsView: View {
    @EnvironmentObject var appState: AppState
    @ObservedObject var repo = LocalDataRepository.shared
    
    var body: some View {
        NavigationStack {
            List {
                Section(appState.isArabic ? "مزامنة البيانات مع SAP S/4HANA" : "SAP S/4HANA Synchronization") {
                    Button {
                        Task { await appState.triggerSync() }
                    } label: {
                        HStack {
                            Image(systemName: "arrow.triangle.2.circlepath")
                            Text(appState.isArabic ? "رفع البيانات وتحديث الأرصدة الآن" : "Sync Outbox & Master Data Now")
                                .fontWeight(.bold)
                        }
                    }
                    
                    HStack {
                        Text(appState.isArabic ? "العمليات المعلقة في الطابور:" : "Queued Offline Events:")
                        Spacer()
                        Text("\(appState.pendingSyncCount)")
                            .bold()
                    }
                }
                
                Section(appState.isArabic ? "سجل العمليات اليومية" : "Today's Transaction Log") {
                    ForEach(repo.salesDocuments) { doc in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(doc.customerNameAr)
                                    .font(.subheadline.bold())
                                Text("\(doc.docType.rawValue) • \(String(format: "%.2f EGP", doc.grandTotal))")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(doc.sapDocNumber ?? doc.syncStatus.rawValue)
                                .font(.caption2.bold().monospaced())
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(doc.syncStatus == .synced ? Color.green.opacity(0.15) : Color.orange.opacity(0.15))
                                .foregroundColor(doc.syncStatus == .synced ? .green : .orange)
                                .clipShape(Capsule())
                        }
                    }
                }
                
                Section {
                    Button(role: .destructive) {
                        appState.logout()
                    } label: {
                        Text(appState.isArabic ? "تسجيل الخروج" : "Sign Out")
                    }
                }
            }
            .navigationTitle(appState.isArabic ? "المزامنة والتقارير" : "Sync & Reports")
        }
    }
}
