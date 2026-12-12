import SwiftUI

struct RootNavigationView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        Group {
            if appState.isAuthenticated, let user = appState.currentUser {
                MainTabContainerView(user: user)
            } else {
                LoginView()
            }
        }
        .animation(.easeInOut(duration: 0.25), value: appState.isAuthenticated)
    }
}

struct MainTabContainerView: View {
    @EnvironmentObject var appState: AppState
    let user: SalesmanProfile
    
    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label(appState.isArabic ? "الرئيسية" : "Dashboard", systemImage: "gauge.with.dots.needle.67percent")
                }
            
            JourneyPlanView()
                .tabItem {
                    Label(appState.isArabic ? "خط السير" : "Journey Plan", systemImage: "map.fill")
                }
            
            if user.roleType != .preSales {
                VanInventoryView()
                    .tabItem {
                        Label(appState.isArabic ? "مخزن السيارة" : "Van Stock", systemImage: "box.truck.fill")
                    }
            } else {
                PreSalesOrderTrackerView()
                    .tabItem {
                        Label(appState.isArabic ? "أوامر البيع" : "SAP Orders", systemImage: "doc.text.magnifyingglass")
                    }
            }
            
            SyncAndReportsView()
                .tabItem {
                    Label(appState.isArabic ? "المزامنة والتقارير" : "Sync & Reports", systemImage: "arrow.triangle.2.circlepath.circle.fill")
                }
                .badge(appState.pendingSyncCount > 0 ? appState.pendingSyncCount : 0)
        }
        .tint(Color(hex: "0066CC"))
    }
}
