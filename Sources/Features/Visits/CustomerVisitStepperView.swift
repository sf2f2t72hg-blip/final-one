import SwiftUI

struct CustomerVisitStepperView: View {
    @EnvironmentObject var appState: AppState
    @ObservedObject var repo = LocalDataRepository.shared
    @Environment(\.dismiss) var dismiss
    
    let customer: Customer
    @State private var surveyCompleted = false
    @State private var showSurveySheet = false
    @State private var showInvoiceSheet = false
    @State private var showReturnSheet = false
    @State private var showCollectionSheet = false
    @State private var visitNotes = ""
    
    var liveCustomer: Customer {
        repo.customers.first(where: { $0.sapCustomerCode == customer.sapCustomerCode }) ?? customer
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Customer 360 & Credit Header (RT04)
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(appState.isArabic ? liveCustomer.nameAr : liveCustomer.nameEn)
                                .font(.title3.bold())
                            Text("SAP BP: \(liveCustomer.sapCustomerCode) • \(liveCustomer.category)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                    }
                    
                    Divider()
                    
                    HStack {
                        CreditMetricBox(
                            title: appState.isArabic ? "المديونية" : "Current Debt",
                            value: liveCustomer.currentDebt,
                            color: .red
                        )
                        Spacer()
                        CreditMetricBox(
                            title: appState.isArabic ? "حد الائتمان" : "Credit Limit",
                            value: liveCustomer.creditLimit,
                            color: .primary
                        )
                        Spacer()
                        CreditMetricBox(
                            title: appState.isArabic ? "المتاح" : "Available",
                            value: liveCustomer.availableCredit,
                            color: .green
                        )
                    }
                }
                .padding()
                .background(Color.surfaceCard)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                
                // Visit Activity Steps
                VStack(alignment: .leading, spacing: 10) {
                    Text(appState.isArabic ? "خطوات الزيارة" : "Visit Activities")
                        .font(.subheadline.bold())
                        .foregroundStyle(.secondary)
                    
                    // Step 1: Market Survey
                    Button { showSurveySheet = true } label: {
                        VisitStepCard(
                            stepNum: "1",
                            title: appState.isArabic ? "الاستقصاء الميداني" : "Market Survey",
                            subtitle: appState.isArabic ? "فحص الثلاجات والأصناف بالموقع" : "Check shelf availability & assets",
                            isDone: surveyCompleted,
                            icon: "checklist"
                        )
                    }
                    
                    // Step 2: Sales Invoice / Pre-Sales Order / Delivery
                    Button { showInvoiceSheet = true } label: {
                        VisitStepCard(
                            stepNum: "2",
                            title: primarySalesStepTitle,
                            subtitle: primarySalesStepSubtitle,
                            isDone: false,
                            icon: "cart.fill.badge.plus"
                        )
                    }
                    
                    // Step 3: Returns (RT03)
                    Button { showReturnSheet = true } label: {
                        VisitStepCard(
                            stepNum: "3",
                            title: appState.isArabic ? "تسجيل مرتجع (RT03)" : "Customer Return (RT03)",
                            subtitle: appState.isArabic ? "مرتجع صالح أو تالف أو منتهي الصلاحية" : "Saleable, Damaged, or Expired items",
                            isDone: false,
                            icon: "arrow.uturn.backward.circle.fill"
                        )
                    }
                    
                    // Step 4: Collection (RT04)
                    Button { showCollectionSheet = true } label: {
                        VisitStepCard(
                            stepNum: "4",
                            title: appState.isArabic ? "تحصيل مديونية (RT04)" : "AR Payment Collection (RT04)",
                            subtitle: appState.isArabic ? "سداد فواتير مفتوحة (نقدي / شيك)" : "Settle open SAP invoices (Cash/Cheque)",
                            isDone: false,
                            icon: "banknote.fill"
                        )
                    }
                }
                
                // Close Visit Button
                Button {
                    repo.markCustomerVisited(liveCustomer.sapCustomerCode)
                    dismiss()
                } label: {
                    Text(appState.isArabic ? "إنهاء وحفظ ملخص الزيارة" : "Complete & Close Visit")
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.brandDark)
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .padding(.top, 8)
            }
            .padding()
        }
        .background(Color(UIColor.systemGroupedBackground))
        .navigationTitle(appState.isArabic ? "تنفيذ الزيارة" : "Visit Execution")
        .sheet(isPresented: $showSurveySheet) {
            SurveySheetView(customer: liveCustomer, isCompleted: $surveyCompleted)
        }
        .sheet(isPresented: $showInvoiceSheet) {
            CreateSalesDocumentView(customer: liveCustomer, isReturnMode: false)
        }
        .sheet(isPresented: $showReturnSheet) {
            CreateSalesDocumentView(customer: liveCustomer, isReturnMode: true)
        }
        .sheet(isPresented: $showCollectionSheet) {
            CollectionSheetView(customer: liveCustomer)
        }
    }
    
    private var primarySalesStepTitle: String {
        switch appState.currentUser?.roleType {
        case .vanSales, .none:
            return appState.isArabic ? "إصدار فاتورة بيع مباشر (RT02)" : "Create Direct Invoice (RT02)"
        case .preSales:
            return appState.isArabic ? "إنشاء أمر بيع مسبق (PS01)" : "Create Pre-Sales Order (PS01)"
        case .delivery:
            return appState.isArabic ? "تسليم أمر بيع وتحويله لفاتورة (DIS02)" : "Deliver Order & Invoice (DIS02)"
        }
    }
    
    private var primarySalesStepSubtitle: String {
        switch appState.currentUser?.roleType {
        case .vanSales, .none:
            return appState.isArabic ? "البيع من مخزن السيارة + العروض والضريبة" : "Sell from van stock with auto-promos"
        case .preSales:
            return appState.isArabic ? "حجز كميات من المستودع الرئيسي" : "Book order against central warehouse"
        case .delivery:
            return appState.isArabic ? "تأكيد الكميات المسلمة وطباعة الفاتورة" : "Confirm delivered qty & bill"
        }
    }
}

struct CreditMetricBox: View {
    let title: String
    let value: Double
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(String(format: "%.2f", value))
                .font(.subheadline.bold().monospacedDigit())
                .foregroundColor(color)
        }
    }
}

struct VisitStepCard: View {
    let stepNum: String
    let title: String
    let subtitle: String
    let isDone: Bool
    let icon: String
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(isDone ? Color.green : Color.brandPrimary.opacity(0.15))
                    .frame(width: 36, height: 36)
                if isDone {
                    Image(systemName: "checkmark")
                        .font(.caption.bold())
                        .foregroundColor(.white)
                } else {
                    Text(stepNum)
                        .font(.subheadline.bold())
                        .foregroundColor(.brandPrimary)
                }
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.bold())
                    .foregroundColor(.primary)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: icon)
                .foregroundColor(.brandPrimary)
        }
        .padding()
        .background(Color.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct SurveySheetView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    let customer: Customer
    @Binding var isCompleted: Bool
    
    @State private var monthlyVolumeTier = "أكثر من 5000 ج"
    @State private var hasCompanyAssets = true
    
    var body: some View {
        NavigationStack {
            Form {
                Section(appState.isArabic ? "أسئلة الاستقصاء" : "Survey Questions") {
                    Picker(appState.isArabic ? "متوسط مسحوبات العميل شهرياً" : "Avg Monthly Purchase", selection: $monthlyVolumeTier) {
                        Text("أكثر من 5000 ج").tag("أكثر من 5000 ج")
                        Text("أقل من 5000 ج").tag("أقل من 5000 ج")
                    }
                    Toggle(appState.isArabic ? "هل بحوزته أمانات / ثلاجات؟" : "Company Assets On-Site?", isOn: $hasCompanyAssets)
                }
            }
            .navigationTitle(appState.isArabic ? "استقصاء العميل" : "Customer Survey")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(appState.isArabic ? "حفظ" : "Save") {
                        isCompleted = true
                        appState.repository.enqueueOutboxEvent(
                            entityType: "SURVEY_RESPONSE",
                            entityLocalUUID: UUID(),
                            endpoint: "/sap/opu/odata4/sap/zsd_field_sales_srv/SurveyResponses",
                            payloadJSON: "{\"customer\":\"\(customer.sapCustomerCode)\"}"
                        )
                        appState.refreshPendingCount()
                        dismiss()
                    }
                }
            }
        }
    }
}
