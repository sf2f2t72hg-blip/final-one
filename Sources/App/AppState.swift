import Foundation
import SwiftUI
import Combine

enum SalesRoleType: String, CaseIterable, Codable, Identifiable {
    case vanSales = "VAN_SALES"
    case preSales = "PRE_SALES"
    case delivery = "DELIVERY"
    
    var id: String { rawValue }
    
    func title(isArabic: Bool) -> String {
        switch self {
        case .vanSales: return isArabic ? "بيع مباشر (سيارة)" : "Van Sales (RT01–RT04)"
        case .preSales: return isArabic ? "بيع مسبق (أوامر بيع)" : "Pre-Sales (PS01)"
        case .delivery: return isArabic ? "مندوب تسليم" : "Delivery Driver (DIS02)"
        }
    }
}

@MainActor
final class AppState: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var isArabic: Bool = true
    @Published var isDayOpen: Bool = false
    @Published var currentUser: SalesmanProfile?
    @Published var pendingSyncCount: Int = 0
    @Published var lastSyncDate: Date?
    @Published var isSyncing: Bool = false
    @Published var syncBannerMessage: String?
    
    let repository: LocalDataRepository
    let syncCoordinator: SyncCoordinator
    
    init() {
        let repo = LocalDataRepository.shared
        self.repository = repo
        self.syncCoordinator = SyncCoordinator(repository: repo)
        self.refreshPendingCount()
    }
    
    func loginDemo(role: SalesRoleType) {
        let profile = SalesmanProfile(
            id: UUID(),
            sapEmployeeCode: "ALM-SM-104",
            nameAr: "أحمد سمير إسماعيل",
            nameEn: "Ahmed Samir Ismail",
            roleType: role,
            vanWarehouseCode: role == .preSales ? "MAIN-WH01" : "VAN-CAI-04",
            plantCode: "1000",
            creditControlArea: "ALM1",
            activeShiftId: nil
        )
        self.currentUser = profile
        self.repository.seedInitialDataIfNeeded(for: role)
        self.isAuthenticated = true
        self.refreshPendingCount()
    }
    
    func toggleDayShift(lat: Double = 30.0444, lng: Double = 31.2357) {
        isDayOpen.toggle()
        if isDayOpen {
            currentUser?.activeShiftId = "SHF-\(Int(Date().timeIntervalSince1970))"
        } else {
            currentUser?.activeShiftId = nil
        }
        repository.enqueueOutboxEvent(
            entityType: isDayOpen ? "SHIFT_OPEN" : "SHIFT_CLOSE",
            entityLocalUUID: UUID(),
            endpoint: "/sap/opu/odata4/sap/zsd_field_sales_srv/ShiftLog",
            payloadJSON: "{\"employee\":\"\(currentUser?.sapEmployeeCode ?? "")\",\"lat\":\(lat),\"lng\":\(lng)}"
        )
        refreshPendingCount()
    }
    
    func triggerSync() async {
        guard !isSyncing else { return }
        isSyncing = true
        let result = await syncCoordinator.performFullSync()
        isSyncing = false
        lastSyncDate = Date()
        refreshPendingCount()
        syncBannerMessage = isArabic ? "تمت المزامنة: \(result.uploadedCount) عملية مرفوعة" : "Synced: \(result.uploadedCount) transactions uploaded"
        try? await Task.sleep(nanoseconds: 3_000_000_000)
        syncBannerMessage = nil
    }
    
    func refreshPendingCount() {
        pendingSyncCount = repository.pendingOutboxCount()
    }
    
    func logout() {
        isAuthenticated = false
        currentUser = nil
    }
}
