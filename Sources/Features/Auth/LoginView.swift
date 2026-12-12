import SwiftUI

struct LoginView: View {
    @EnvironmentObject var appState: AppState
    @State private var employeeCode: String = "ALM-SM-104"
    @State private var password: String = "••••••••"
    @State private var selectedRole: SalesRoleType = .vanSales
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                HStack {
                    Spacer()
                    Button {
                        appState.isArabic.toggle()
                    } label: {
                        Text(appState.isArabic ? "English" : "العربية")
                            .font(.subheadline.bold())
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.brandPrimary.opacity(0.12))
                            .foregroundColor(.brandPrimary)
                            .clipShape(Capsule())
                    }
                }
                
                Spacer()
                
                VStack(spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(Color.brandDark)
                            .frame(width: 76, height: 76)
                        Image(systemName: "box.truck.badge.clock.fill")
                            .font(.system(size: 34))
                            .foregroundColor(Color(hex: "38BDF8"))
                    }
                    
                    Text(appState.isArabic ? "المنيري للمبيعات الميدانية" : "Almonairy Field Sales")
                        .font(.title2.bold())
                    
                    Text("SAP S/4HANA Private Cloud Integrated")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                VStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(appState.isArabic ? "نوع الدورة / الصلاحية" : "Operational Role Mode")
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)
                        Picker("Role", selection: $selectedRole) {
                            ForEach(SalesRoleType.allCases) { role in
                                Text(role.title(isArabic: appState.isArabic)).tag(role)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    
                    TextField(appState.isArabic ? "كود المندوب (SAP ID)" : "SAP Employee ID", text: $employeeCode)
                        .textFieldStyle(.roundedBorder)
                        .font(.body.monospaced())
                    
                    SecureField(appState.isArabic ? "كلمة المرور" : "Password", text: $password)
                        .textFieldStyle(.roundedBorder)
                }
                .padding()
                .background(Color.surfaceCard)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                
                Button {
                    appState.loginDemo(role: selectedRole)
                } label: {
                    HStack {
                        Image(systemName: "lock.open.fill")
                        Text(appState.isArabic ? "دخول النظام (HH01)" : "Sign In to SAP Field App")
                            .fontWeight(.bold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.brandPrimary)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                
                Spacer()
                
                Text("Almonairy Holding • Project HORUS Secured")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .padding(24)
            .background(Color(UIColor.systemGroupedBackground))
        }
    }
}
