import SwiftUI

struct CollectionSheetView: View {
    @EnvironmentObject var appState: AppState
    @ObservedObject var repo = LocalDataRepository.shared
    @Environment(\.dismiss) var dismiss
    
    let customer: Customer
    @State private var paymentMethod: PaymentMethod = .cash
    @State private var lumpSumText: String = ""
    @State private var chequeNumber: String = ""
    @State private var bankName: String = ""
    @State private var chequeDueDate: String = "2026-12-30"
    @State private var allocations: [String: Double] = [:]
    
    var customerOpenInvoices: [OpenInvoice] {
        repo.openInvoices
            .filter { $0.customerCode == customer.sapCustomerCode && $0.remainingAmount > 0 }
            .sorted { $0.dueDate < $1.dueDate } // FIFO oldest first
    }
    
    var totalAllocated: Double {
        allocations.values.reduce(0, +)
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Form {
                    Section(appState.isArabic ? "طريقة التحصيل" : "Collection Method") {
                        Picker("Method", selection: $paymentMethod) {
                            Text(appState.isArabic ? "نقدي" : "Cash").tag(PaymentMethod.cash)
                            Text(appState.isArabic ? "شيك" : "Cheque").tag(PaymentMethod.cheque)
                        }
                        .pickerStyle(.segmented)
                        
                        if paymentMethod == .cheque {
                            TextField(appState.isArabic ? "رقم الشيك" : "Cheque Number", text: $chequeNumber)
                            TextField(appState.isArabic ? "اسم البنك" : "Bank Name", text: $bankName)
                            TextField(appState.isArabic ? "تاريخ الاستحقاق" : "Cheque Due Date", text: $chequeDueDate)
                        }
                    }
                    
                    Section(appState.isArabic ? "سداد دفعة (توزيع تلقائي الأقدم فالأحدث FIFO)" : "Lump-Sum FIFO Auto-Allocate") {
                        HStack {
                            TextField(appState.isArabic ? "المبلغ المحصل (EGP)" : "Amount (EGP)", text: $lumpSumText)
                                .keyboardType(.decimalPad)
                            Button(appState.isArabic ? "توزيع" : "Allocate") {
                                allocateFIFO()
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                    
                    Section(appState.isArabic ? "الفواتير المستحقة من SAP" : "SAP Open AR Invoices") {
                        if customerOpenInvoices.isEmpty {
                            Text(appState.isArabic ? "لا توجد فواتير مفتوحة على العميل" : "No open invoices")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(customerOpenInvoices) { inv in
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("SAP Inv #\(inv.invoiceNumber)")
                                            .font(.subheadline.bold().monospaced())
                                        Text(appState.isArabic ? "الاستحقاق: \(inv.dueDate)" : "Due: \(inv.dueDate)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    VStack(alignment: .trailing, spacing: 2) {
                                        Text(String(format: "%.2f EGP", inv.remainingAmount))
                                            .font(.subheadline.bold())
                                        if let paid = allocations[inv.invoiceNumber], paid > 0 {
                                            Text(appState.isArabic ? "سداد: \(String(format: "%.2f", paid))" : "Pay: \(String(format: "%.2f", paid))")
                                                .font(.caption.bold())
                                                .foregroundColor(.green)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                
                Button {
                    saveCollectionReceipt()
                } label: {
                    Text(appState.isArabic ? "تأكيد التحصيل (\(String(format: "%.2f", totalAllocated)) EGP)" : "Confirm Collection (\(String(format: "%.2f", totalAllocated)) EGP)")
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(totalAllocated > 0 ? Color.green : Color.gray)
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .disabled(totalAllocated <= 0)
                .padding()
                .background(Color.surfaceCard)
            }
            .navigationTitle(appState.isArabic ? "تحصيل مديونية (RT04)" : "AR Collection (RT04)")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(appState.isArabic ? "إلغاء" : "Cancel") { dismiss() }
                }
            }
        }
    }
    
    private func allocateFIFO() {
        guard var remainingToAllocate = Double(lumpSumText), remainingToAllocate > 0 else { return }
        var newMap: [String: Double] = [:]
        for inv in customerOpenInvoices {
            if remainingToAllocate <= 0 { break }
            let applied = min(inv.remainingAmount, remainingToAllocate)
            newMap[inv.invoiceNumber] = applied
            remainingToAllocate -= applied
        }
        allocations = newMap
    }
    
    private func saveCollectionReceipt() {
        let receipt = CollectionReceipt(
            localUUID: UUID(),
            sapDocNumber: nil,
            customerCode: customer.sapCustomerCode,
            customerNameAr: customer.nameAr,
            paymentType: paymentMethod,
            amount: totalAllocated,
            chequeNumber: paymentMethod == .cheque ? chequeNumber : nil,
            bankName: paymentMethod == .cheque ? bankName : nil,
            chequeDueDate: paymentMethod == .cheque ? chequeDueDate : nil,
            allocatedInvoices: allocations,
            createdAt: Date(),
            syncStatus: .pending
        )
        repo.saveCollection(receipt)
        appState.refreshPendingCount()
        dismiss()
    }
}
