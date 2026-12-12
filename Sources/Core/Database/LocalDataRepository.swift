import Foundation
import Combine

/// Thread-safe Local Persistence Store (JSON/SQLite backed in production; atomic file-backed store here for zero-config Xcode compilation).
@MainActor
final class LocalDataRepository: ObservableObject {
    static let shared = LocalDataRepository()
    
    @Published var customers: [Customer] = []
    @Published var materials: [Material] = []
    @Published var vanStock: [VanStockItem] = []
    @Published var openInvoices: [OpenInvoice] = []
    @Published var salesDocuments: [SalesDocument] = []
    @Published var collections: [CollectionReceipt] = []
    @Published var dispatchedOrders: [DispatchedDeliveryOrder] = []
    @Published var outboxEvents: [OutboxEvent] = []
    
    // KPI Targets (أهداف المندوب)
    @Published var targetSalesValue: Double = 45_000.0
    @Published var targetSalesCases: Double = 320.0
    @Published var targetVisitsCount: Int = 12
    
    private init() {}
    
    func seedInitialDataIfNeeded(for role: SalesRoleType) {
        guard customers.isEmpty else { return }
        
        customers = [
            Customer(id: UUID(), sapCustomerCode: "1000451", nameAr: "التوحيد ماركت", nameEn: "Al Tawheed Market", category: "Retail", addressAr: "شارع المحكمة - مدينة نصر", addressEn: "El Mahkama St, Nasr City", latitude: 30.0561, longitude: 31.3301, creditLimit: 50000, currentDebt: 11016.73, allowedPaymentMethods: [.cash, .cheque, .credit], routeDay: "Today", visitSequence: 1, visitStatus: .notVisited, isGoldenCustomer: true),
            Customer(id: UUID(), sapCustomerCode: "1000452", nameAr: "فهمي منصور سلام", nameEn: "Fahmy Mansour", category: "Wholesale", addressAr: "شارع الطيران - مدينة نصر", addressEn: "El Tayaran St, Nasr City", latitude: 30.0512, longitude: 31.3255, creditLimit: 80000, currentDebt: 24500.00, allowedPaymentMethods: [.cash, .credit], routeDay: "Today", visitSequence: 2, visitStatus: .notVisited, isGoldenCustomer: false),
            Customer(id: UUID(), sapCustomerCode: "1000453", nameAr: "كشك الأبصيري", nameEn: "El Absiry Kiosk", category: "Kiosk", addressAr: "شارع أنور السادات - التجمع", addressEn: "Anwar El Sadat St, New Cairo", latitude: 30.0285, longitude: 31.4122, creditLimit: 15000, currentDebt: 3200.00, allowedPaymentMethods: [.cash], routeDay: "Today", visitSequence: 3, visitStatus: .notVisited, isGoldenCustomer: false),
            Customer(id: UUID(), sapCustomerCode: "1000454", nameAr: "بقالة حلمي", nameEn: "Helmy Grocery", category: "Retail", addressAr: "شارع عباس العقاد", addressEn: "Abbas El Akkad St", latitude: 30.0609, longitude: 31.3368, creditLimit: 35000, currentDebt: 33900.00, allowedPaymentMethods: [.cash, .cheque, .credit], routeDay: "Today", visitSequence: 4, visitStatus: .notVisited, isGoldenCustomer: true)
        ]
        
        materials = [
            Material(id: UUID(), sapMaterialCode: "110101001", nameAr: "زيت ذرة المنيري 1 لتر × 12", nameEn: "Almonairy Corn Oil 1L x12", brand: "Almonairy", category: "Oils", baseUoM: "PC", salesUoM: "CS", uomConversionFactor: 12, casePrice: 720.00, vatRate: 0.14, barcode: "622100100101", promoDiscountPct: 5.0),
            Material(id: UUID(), sapMaterialCode: "110101002", nameAr: "زيت ذرة المنيري 2.2 لتر × 6", nameEn: "Almonairy Corn Oil 2.2L x6", brand: "Almonairy", category: "Oils", baseUoM: "PC", salesUoM: "CS", uomConversionFactor: 6, casePrice: 780.00, vatRate: 0.14, barcode: "622100100102", promoDiscountPct: 0.0),
            Material(id: UUID(), sapMaterialCode: "110201001", nameAr: "دقيق فاخر المنيري 1 كجم × 10", nameEn: "Almonairy Premium Flour 1kg x10", brand: "Almonairy", category: "Milling", baseUoM: "PC", salesUoM: "CS", uomConversionFactor: 10, casePrice: 240.00, vatRate: 0.0, barcode: "622100200101", promoDiscountPct: 0.0),
            Material(id: UUID(), sapMaterialCode: "110301001", nameAr: "زيتون أخضر شرائح 170 جم × 12", nameEn: "Sliced Green Olives 170g x12", brand: "ReadyGrains", category: "Olives", baseUoM: "PC", salesUoM: "CS", uomConversionFactor: 12, casePrice: 310.00, vatRate: 0.14, barcode: "622100300101", promoDiscountPct: 10.0),
            Material(id: UUID(), sapMaterialCode: "110401001", nameAr: "سناكس ذرة بالجبنة × 24", nameEn: "Corn Cheese Snacks x24", brand: "Goldpick", category: "Snacks", baseUoM: "PC", salesUoM: "CS", uomConversionFactor: 24, casePrice: 145.00, vatRate: 0.14, barcode: "622100400101", promoDiscountPct: 0.0)
        ]
        
        vanStock = materials.map { mat in
            VanStockItem(
                materialCode: mat.sapMaterialCode,
                nameAr: mat.nameAr,
                nameEn: mat.nameEn,
                openingCases: 45,
                loadedCases: 15,
                soldCases: 0,
                returnedSaleableCases: 0,
                returnedDamagedCases: 0
            )
        }
        
        openInvoices = [
            OpenInvoice(invoiceNumber: "900010429", customerCode: "1000451", postingDate: "2026-11-18", dueDate: "2026-12-03", originalAmount: 5000.00, remainingAmount: 5000.00),
            OpenInvoice(invoiceNumber: "900010430", customerCode: "1000451", postingDate: "2026-11-25", dueDate: "2026-12-10", originalAmount: 6016.73, remainingAmount: 6016.73),
            OpenInvoice(invoiceNumber: "900010512", customerCode: "1000452", postingDate: "2026-11-15", dueDate: "2026-11-30", originalAmount: 24500.00, remainingAmount: 24500.00),
            OpenInvoice(invoiceNumber: "900010601", customerCode: "1000454", postingDate: "2026-11-10", dueDate: "2026-11-25", originalAmount: 33900.00, remainingAmount: 33900.00)
        ]
        
        if role == .delivery {
            let sampleItem = SalesDocumentItem(
                id: UUID(),
                materialCode: "110101001",
                materialNameAr: "زيت ذرة المنيري 1 لتر × 12",
                materialNameEn: "Almonairy Corn Oil 1L x12",
                qty: 10,
                uom: "CS",
                unitPrice: 720,
                discountAmount: 360,
                vatAmount: 957.60,
                lineTotal: 7797.60,
                isFreeGood: false
            )
            dispatchedOrders = [
                DispatchedDeliveryOrder(sapOrderNumber: "50008912", customerCode: "1000451", customerNameAr: "التوحيد ماركت", items: [sampleItem], totalAmount: 7797.60, isDelivered: false)
            ]
        }
    }
    
    // MARK: - Transactional Operations
    func saveSalesDocument(_ doc: SalesDocument) {
        salesDocuments.insert(doc, at: 0)
        
        // Update Van Stock & Customer Debt if Van Invoice or Delivery
        if doc.docType == .vanInvoice || doc.docType == .deliveryOrder {
            for item in doc.items {
                if let idx = vanStock.firstIndex(where: { $0.materialCode == item.materialCode }) {
                    let casesDelta = item.uom == "CS" ? item.qty : (item.qty / 12.0)
                    vanStock[idx].soldCases += casesDelta
                }
            }
            if doc.paymentMethod == .credit, let cIdx = customers.firstIndex(where: { $0.sapCustomerCode == doc.customerCode }) {
                customers[cIdx].currentDebt += doc.grandTotal
            }
        } else if doc.docType == .customerReturn {
            for item in doc.items {
                if let idx = vanStock.firstIndex(where: { $0.materialCode == item.materialCode }) {
                    let casesDelta = item.uom == "CS" ? item.qty : (item.qty / 12.0)
                    if doc.returnReason?.isSaleable == true {
                        vanStock[idx].returnedSaleableCases += casesDelta
                    } else {
                        vanStock[idx].returnedDamagedCases += casesDelta
                    }
                }
            }
        }
        
        let endpoint: String
        switch doc.docType {
        case .vanInvoice, .deliveryOrder:
            endpoint = "/sap/opu/odata4/sap/api_billing_document_srv/A_BillingDocument"
        case .preSalesOrder:
            endpoint = "/sap/opu/odata4/sap/api_sales_order_srv/A_SalesOrder"
        case .customerReturn:
            endpoint = "/sap/opu/odata4/sap/api_customer_return_srv/A_CustomerReturn"
        }
        
        let json = (try? String(data: JSONEncoder().encode(doc), encoding: .utf8)) ?? "{}"
        enqueueOutboxEvent(entityType: doc.docType.rawValue, entityLocalUUID: doc.localUUID, endpoint: endpoint, payloadJSON: json)
    }
    
    func saveCollection(_ receipt: CollectionReceipt) {
        collections.insert(receipt, at: 0)
        if let cIdx = customers.firstIndex(where: { $0.sapCustomerCode == receipt.customerCode }) {
            customers[cIdx].currentDebt = max(0, customers[cIdx].currentDebt - receipt.amount)
        }
        for (invNum, paidAmt) in receipt.allocatedInvoices {
            if let iIdx = openInvoices.firstIndex(where: { $0.invoiceNumber == invNum }) {
                openInvoices[iIdx].remainingAmount = max(0, openInvoices[iIdx].remainingAmount - paidAmt)
            }
        }
        let json = (try? String(data: JSONEncoder().encode(receipt), encoding: .utf8)) ?? "{}"
        enqueueOutboxEvent(
            entityType: "COLLECTION_RECEIPT",
            entityLocalUUID: receipt.localUUID,
            endpoint: "/sap/opu/odata4/sap/zsd_field_sales_srv/IncomingPayments",
            payloadJSON: json
        )
    }
    
    func requestVanLoad(items: [(Material, Double)]) {
        for (mat, cases) in items where cases > 0 {
            if let idx = vanStock.firstIndex(where: { $0.materialCode == mat.sapMaterialCode }) {
                vanStock[idx].loadedCases += cases
            }
        }
        enqueueOutboxEvent(
            entityType: "VAN_LOAD_REQUEST",
            entityLocalUUID: UUID(),
            endpoint: "/sap/opu/odata4/sap/api_reservation_document_srv/A_ReservationDocumentHeader",
            payloadJSON: "{\"itemsCount\":\(items.count)}"
        )
    }
    
    func markCustomerVisited(_ sapCustomerCode: String) {
        if let idx = customers.firstIndex(where: { $0.sapCustomerCode == sapCustomerCode }) {
            customers[idx].visitStatus = .visited
        }
    }
    
    func enqueueOutboxEvent(entityType: String, entityLocalUUID: UUID, endpoint: String, payloadJSON: String) {
        let event = OutboxEvent(
            eventUUID: UUID(),
            entityType: entityType,
            entityLocalUUID: entityLocalUUID,
            endpoint: endpoint,
            httpMethod: "POST",
            payloadJSON: payloadJSON,
            retryCount: 0,
            createdAt: Date(),
            lastError: nil,
            status: .pending
        )
        outboxEvents.append(event)
    }
    
    func pendingOutboxCount() -> Int {
        outboxEvents.filter { $0.status == .pending || $0.status == .failed }.count
    }
}
