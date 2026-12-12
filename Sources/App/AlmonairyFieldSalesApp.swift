import SwiftUI

@main
struct AlmonairyFieldSalesApp: App {
    @StateObject private var appState = AppState()
    
    var body: some Scene {
        WindowGroup {
            RootNavigationView()
                .environmentObject(appState)
                .environment(\.layoutDirection, appState.isArabic ? .rightToLeft : .leftToRight)
                .environment(\.locale, Locale(identifier: appState.isArabic ? "ar-EG" : "en-US"))
        }
    }
}
