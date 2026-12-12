import SwiftUI

extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        var rgbValue: UInt64 = 0
        scanner.scanHexInt64(&rgbValue)
        let r = Double((rgbValue & 0xFF0000) >> 16) / 255.0
        let g = Double((rgbValue & 0x00FF00) >> 8) / 255.0
        let b = Double(rgbValue & 0x0000FF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
    
    static let brandPrimary = Color(hex: "0066CC")
    static let brandDark = Color(hex: "0A0A0A")
    static let surfaceCard = Color(UIColor.secondarySystemGroupedBackground)
}

struct SyncStatusPill: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        Button {
            Task { await appState.triggerSync() }
        } label: {
            HStack(spacing: 6) {
                if appState.isSyncing {
                    ProgressView()
                        .scaleEffect(0.75)
                } else {
                    Image(systemName: appState.pendingSyncCount == 0 ? "checkmark.icloud.fill" : "arrow.triangle.2.circlepath")
                        .font(.caption.bold())
                }
                Text(statusLabel)
                    .font(.caption.bold())
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(appState.pendingSyncCount == 0 ? Color.green.opacity(0.15) : Color.orange.opacity(0.18))
            .foregroundColor(appState.pendingSyncCount == 0 ? .green : .orange)
            .clipShape(Capsule())
        }
    }
    
    private var statusLabel: String {
        if appState.isSyncing {
            return appState.isArabic ? "جاري المزامنة..." : "Syncing..."
        }
        if appState.pendingSyncCount == 0 {
            return appState.isArabic ? "مُحدّث مع SAP" : "SAP Synced"
        }
        return appState.isArabic ? "\(appState.pendingSyncCount) معلق" : "\(appState.pendingSyncCount) Pending"
    }
}
