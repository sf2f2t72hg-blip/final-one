import SwiftUI

struct CreateSalesDocumentView: View {
    @EnvironmentObject var appState: AppState
    @ObservedObject var repo = LocalDataRepository.shared
    @Environment(\.dismiss) var dismiss
    
    let customer: Customer
    let isReturnMode: Bool
    
    @State private var selectedPayment: PaymentMethod = .cash
    @State private var selectedReturnReason: ReturnReasonCode = .unsold
    @State private var quantities: [String: Double] = [:] // materialCode -> Cases
    @State private var validationAlert: String?
    
    var isVanStockEnforced: Bool {
        !isReturnMode && (appState.currentUser?.roleType == .vanSales || appState.currentUser?.roleType == .delivery)
    }
    
    var computedLines: [SalesDocumentItem] {
        repo.materials.compactMap { mat in
            let qty = quantities[mat.sapMaterialCode] ?? 0
            guard qty > 0 else { return nil }
            let gross = qty * mat.casePrice
            let discount = isReturnMode ? 0 : (gross * (mat.promoDiscountPct / 100.0))
            let net = gross - discount
            let vat = net * mat.vatRate
            return SalesDocumentItem(
                id: UUID(),
                materialCode: mat.sapMaterialCode,
                materialNameAr: mat.nameAr,
                materialNameEn: mat.nameEn,
                qty: qty,
                uom: mat.salesUoM,
                unitPrice: mat.casePrice,
                discountAmount: discount,
                vatAmount: vat,
                lineTotal: net + vat,
                isFreeGood: false
            )
        }
    }
    
    var subtotal: Double { computedLines.reduce(0) { $0 + ($1.qty * $1.unitPrice) } }
    var totalDiscount: Double { computedLines.reduce(0) { $0 + $1.discountAmount } }
    var totalVAT: Double { computedLines.reduce(0) { $0 + $1.vatAmount } }
    var grandTotal: Double { computedLines.reduce(0) { $0 + $1.lineTotal } }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Header Controls (Payment Method or Return Reason)
                VStack(spacing: 10) {
                    if isReturnMode {
                        Picker(appState.isArabic ? "سبب المرتجع" : "Return Reason", selection: $selectedReturnReason) {
                            ForEach(ReturnReasonCode.allCases) { reason in
                                Text(reason.label(isArabic: appState.isArabic)).tag(reason)
                            }
                        }
                        .pickerStyle(.menu)
                    } else {
                        Picker(appState.isArabic ? "طريقة السداد" : "Payment Method", selection: $selectedPayment) {
                            ForEach(customer.allowedPaymentMethods) { method in
                                Text(method.label(isArabic: appState.isArabic)).tag(method)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                }
                .padding()
                .background(Color.surfaceCard)
                
                // Catalog List
                List(repo.materials) { mat in
                    let available = repo.vanStock.first(where: { $0.materialCode == mat.sapMaterialCode })?.currentAvailableCases ?? 0
                    let currentQty = quantities[mat.sapMaterialCode] ?? 0
                    
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(appState.isArabic ? mat.nameAr : mat.nameEn)
                                .font(.subheadline.bold())
                            HStack(spacing: 10) {
                                Text("\(String(format: "%.2f", mat.casePrice)) EGP / \(mat.salesUoM)")
                                    .font(.caption.bold())
                                    .foregroundColor(.brandPrimary)
                                if isVanStockEnforced {
                                    Text(appState.isArabic ? "المتاح بالسيارة: \(Int(available))" : "Van Stock: \(Int(available))")
                                        .font(.caption2)
                                        .foregroundColor(available > 0 ? .green : .red)
                                }
                            }
                            if !isReturnMode && mat.promoDiscountPct > 0 {
                                Text(appState.isArabic ? "عرض خصم تلقائي \(Int(mat.promoDiscountPct))%" : "Auto Promo: \(Int(mat.promoDiscountPct))% Off")
                                    .font(.caption2.bold())
                                    .foregroundColor(.orange)
                            }
                        }
                        
                        Spacer()
                        
                        // Stepper Control
                        HStack(spacing: 10) {
                            Button {
                                if currentQty > 0 {
                                    quantities[mat.sapMaterialCode] = currentQty - 1
                                }
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .font(.title3)
                                    .foregroundColor(.secondary)
                            }
                            .buttonStyle(.plain)
                            
                            Text("\(Int(currentQty))")
                                .font(.headline.monospacedDigit())
                                .frame(minWidth: 28)
                            
                            Button {
                                if isVanStockEnforced && (currentQty + 1) > available {
                                    validationAlert = appState.isArabic
                                        ? "الكمية المطلوبة تتجاوز رصيد السيارة المتاح (\(Int(available)) كرتونة)"
                                        : "Requested quantity exceeds available van stock (\(Int(available)) CS)."
                                } else {
                                    quantities[mat.sapMaterialCode] = currentQty + 1
                                }
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title3)
                                    .foregroundColor(.brandPrimary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }
                
                // Bottom Financial Summary & Confirm Bar
                VStack(spacing: 10) {
                    HStack {
                        Text(appState.isArabic ? "الإجمالي قبل الضريبة:" : "Net Subtotal:")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(String(format: "%.2f EGP", subtotal - totalDiscount))
                            .font(.caption.bold())
                    }
                    HStack {
                        Text(appState.isArabic ? "ضريبة القيمة المضافة (VAT):" : "VAT:")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(String(format: "%.2f EGP", totalVAT))
                            .font(.caption.bold())
                    }
                    HStack {
                        Text(appState.isArabic ? "الإجمالي النهائي:" : "Grand Total:")
                            .font(.headline)
                        Spacer()
                        Text(String(format: "%.2f EGP", grandTotal))
                            .font(.headline.bold())
                            .foregroundColor(.brandPrimary)
                    }
                    
                    Button {
                        confirmAndSaveDocument()
                    } label: {
                        Text(confirmButtonLabel)
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(computedLines.isEmpty ? Color.gray : (isReturnMode ? Color.orange : Color.brandPrimary))
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .disabled(computedLines.isEmpty)
                }
                .padding()
                .background(Color.surfaceCard)
            }
            .navigationTitle(screenTitle)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(appState.isArabic ? "إلغاء" : "Cancel") { dismiss() }
                }
            }
            .alert(appState.isArabic ? "تنبيه الرصيد / الائتمان" : "Guardrail Alert", isPresented: Binding(get: { validationAlert != nil }, set: { if !$0 { validationAlert = nil } })) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(validationAlert ?? "")
            }
        }
    }
    
    private var screenTitle: String {
        if isReturnMode {
            return appState.isArabic ? "تسجيل مرتجع (RT03)" : "Customer Return (RT03)"
        }
        return appState.currentUser?.roleType == .preSales
            ? (appState.isArabic ? "أمر بيع (PS01)" : "Pre-Sales Order (PS01)")
            : (appState.isArabic ? "فاتورة مبيعات (RT02)" : "Sales Invoice (RT02)")
    }
    
    private var confirmButtonLabel: String {
        if isReturnMode {
            return appState.isArabic ? "تأكيد المرتجع والترحيل" : "Confirm Return"
        }
        return appState.isArabic ? "إنهاء وتأكيد الفاتورة" : "Confirm & Post Document"
    }
    
    private func confirmAndSaveDocument() {
        // Credit Limit Guardrail
        if !isReturnMode && selectedPayment == .credit && grandTotal > customer.availableCredit {
            validationAlert = appState.isArabic
                ? "قيمة الفاتورة (\(String(format: "%.2f", grandTotal))) تتجاوز الحد الائتماني المتاح للعميل (\(String(format: "%.2f", customer.availableCredit)))."
                : "Invoice total exceeds customer available credit limit (\(String(format: "%.2f", customer.availableCredit)) EGP)."
            return
        }
        
        let docType: SalesDocType
        if isReturnMode {
            docType = .customerReturn
        } else if appState.currentUser?.roleType == .preSales {
            docType = .preSalesOrder
        } else if appState.currentUser?.roleType == .delivery {
            docType = .deliveryOrder
        } else {
            docType = .vanInvoice
        }
        
        let doc = SalesDocument(
            localUUID: UUID(),
            sapDocNumber: nil,
            docType: docType,
            customerCode: customer.sapCustomerCode,
            customerNameAr: customer.nameAr,
            paymentMethod: selectedPayment,
            subtotal: subtotal,
            discountTotal: totalDiscount,
            vatTotal: totalVAT,
            grandTotal: grandTotal,
            returnReason: isReturnMode ? selectedReturnReason : nil,
            createdAt: Date(),
            gpsLat: customer.latitude,
            gpsLng: customer.longitude,
            syncStatus: .pending,
            items: computedLines
        )
        
        repo.saveSalesDocument(doc)
        appState.refreshPendingCount()
        dismiss()
    }
}
