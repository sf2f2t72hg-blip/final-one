import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var appState: AppState
    @ObservedObject var repo = LocalDataRepository.shared
    
    var totalSalesValue: Double {
        repo.salesDocuments
            .filter { $0.docType != .customerReturn }
            .reduce(0) { $0 + $1.grandTotal }
    }
    
    var visitedCount: Int {
        repo.customers.filter { $0.visitStatus == .visited }.count
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if let banner = appState.syncBannerMessage {
                        Text(banner)
                            .font(.caption.bold())
                            .frame(maxWidth: .infinity)
                            .padding(10)
                            .background(Color.green.opacity(0.15))
                            .foregroundColor(.green)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    
                    // Salesman Shift Card (HH01 Open/Close Day)
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(appState.isArabic ? (appState.currentUser?.nameAr ?? "") : (appState.currentUser?.nameEn ?? ""))
                                    .font(.headline)
                                Text("\(appState.currentUser?.sapEmployeeCode ?? "") • \(appState.currentUser?.roleType.title(isArabic: appState.isArabic) ?? "")")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button {
                                appState.toggleDayShift()
                            } label: {
                                Label(
                                    appState.isDayOpen
                                        ? (appState.isArabic ? "إنهاء اليوم" : "Close Day")
                                        : (appState.isArabic ? "فتح يوم جديد" : "Open Day"),
                                    systemImage: appState.isDayOpen ? "lock.fill" : "lock.open.fill"
                                )
                                .font(.caption.bold())
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(appState.isDayOpen ? Color.red.opacity(0.15) : Color.green)
                                .foregroundColor(appState.isDayOpen ? .red : .white)
                                .clipShape(Capsule())
                            }
                        }
                    }
                    .padding()
                    .background(Color.surfaceCard)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    
                    // KPI Gauges Grid (أهداف المندوب)
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                        KPIGaugeCard(
                            title: appState.isArabic ? "إجمالي البيع (EGP)" : "Total Sales (EGP)",
                            actual: totalSalesValue,
                            target: repo.targetSalesValue,
                            color: .brandPrimary
                        )
                        KPIGaugeCard(
                            title: appState.isArabic ? "عدد الزيارات" : "Customer Visits",
                            actual: Double(visitedCount),
                            target: Double(repo.customers.count),
                            color: .green
                        )
                        KPIGaugeCard(
                            title: appState.isArabic ? "التحصيلات (EGP)" : "Collections (EGP)",
                            actual: repo.collections.reduce(0) { $0 + $1.amount },
                            target: 30000,
                            color: .orange
                        )
                        KPIGaugeCard(
                            title: appState.isArabic ? "زيارات فعالة %" : "Effective Visits %",
                            actual: visitedCount > 0 ? 100 : 0,
                            target: 100,
                            color: .purple
                        )
                    }
                    
                    // Quick Actions
                    VStack(alignment: .leading, spacing: 10) {
                        Text(appState.isArabic ? "إجراءات سريعة" : "Quick Actions")
                            .font(.subheadline.bold())
                            .foregroundStyle(.secondary)
                        
                        NavigationLink(destination: JourneyPlanView()) {
                            ActionRowView(
                                icon: "person.crop.circle.badge.checkmark",
                                title: appState.isArabic ? "بدء زيارة عميل (خط السير)" : "Start Customer Visit",
                                subtitle: appState.isArabic ? "\(repo.customers.count - visitedCount) عملاء متبقين اليوم" : "\(repo.customers.count - visitedCount) customers remaining",
                                tint: .brandPrimary
                            )
                        }
                        
                        if appState.currentUser?.roleType == .vanSales {
                            NavigationLink(destination: VanLoadRequestView()) {
                                ActionRowView(
                                    icon: "shippingbox.and.arrow.backward.fill",
                                    title: appState.isArabic ? "طلب تحميل بضاعة (RT01)" : "New Van Load Request (RT01)",
                                    subtitle: appState.isArabic ? "طلب تعبئة مخزن السيارة من SAP" : "Request stock transfer to van",
                                    tint: .teal
                                )
                            }
                        }
                    }
                }
                .padding()
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationTitle(appState.isArabic ? "لوحة الأداء" : "Performance")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    SyncStatusPill()
                }
            }
        }
    }
}

struct KPIGaugeCard: View {
    let title: String
    let actual: Double
    let target: Double
    let color: Color
    
    var progress: Double {
        guard target > 0 else { return 0 }
        return min(1.0, actual / target)
    }
    
    var body: some View {
        VStack(spacing: 10) {
            Text(title)
                .font(.caption.bold())
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            
            Gauge(value: progress) {
                EmptyView()
            } currentValueLabel: {
                Text("\(Int(progress * 100))%")
                    .font(.headline.bold())
                    .foregroundColor(color)
            }
            .gaugeStyle(.accessoryCircular)
            .tint(color)
            .scaleEffect(1.25)
            .padding(.vertical, 6)
            
            VStack(spacing: 2) {
                Text(String(format: "%.0f", actual))
                    .font(.subheadline.bold())
                Text("/ \(String(format: "%.0f", target))")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

struct ActionRowView: View {
    let icon: String
    let title: String
    let subtitle: String
    let tint: Color
    
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.white)
                .frame(width: 42, height: 42)
                .background(tint)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.bold())
                    .foregroundColor(.primary)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.forward")
                .font(.caption.bold())
                .foregroundStyle(.tertiary)
        }
        .padding()
        .background(Color.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
