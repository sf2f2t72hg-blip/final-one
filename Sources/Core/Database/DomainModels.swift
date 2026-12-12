import Foundation

enum SyncStatus: String, Codable {
    case pending = "PENDING"
    case syncing = "SYNCING"
    case synced = "SYNCED"
    case failed = "FAILED"
}

enum PaymentMethod: String, CaseIterable, Codable, Identifiable {
    case cash = "CASH"
    case cheque = "CHEQUE"
    case credit = "CREDIT"
    
    var id: String { rawValue }
    
    func label(isArabic: Bool) -> String {
        switch self {
        case .cash: return isArabic ? "نقدي" : "Cash"
        case .cheque: return isArabic ? "شيك" : "Cheque"
        case .credit: return isArabic ? "آجل" : "Credit"
        }
    }
}

enum SalesDocType: String, Codable {
    case vanInvoice = "VAN_INVOICE"       // RT02
    case preSalesOrder = "PRE_SALES_OR"   // PS01
    case deliveryOrder = "DELIVERY_DN"    // DIS02
    case customerReturn = "RETURN_RE"     // RT03
}

enum ReturnReasonCode: String, CaseIterable, Codable, Identifiable {
    case unsold = "UNSOLD"
    case damaged = "DAMAGED"
    case expired = "EXPIRED"
    
    var id: String { rawValue }
    
    func label(isArabic: Bool) -> String {
        switch self {
        case .unsold: return isArabic ? "مرتجع طبيعي (صالح للبيع)" : "Unsold / Normal (Saleable)"
        case .damaged: return isArabic ? "تالف" : "Damaged (Non-Saleable)"
        case .expired: return isArabic ? "منتهي الصلاحية" : "Expired (Non-Saleable)"
        }
    }
    
    var isSaleable: Bool {
        self == .unsold
    }
}

enum VisitStatus: String, Codable {
    case notVisited = "NOT_VISITED"
    case inProgress = "IN_PROGRESS"
    case visited = "VISITED"
    case skipped = "SKIPPED"
}

struct SalesmanProfile: Identifiable, Codable {
    let id: UUID
    let sapEmployeeCode: String
    let nameAr: String
    let nameEn: String
    var roleType: SalesRoleType
    let vanWarehouseCode: String
    let plantCode: String
    let creditControlArea: String
    var activeShiftId: String?
}

struct Customer: Identifiable, Codable {
    let id: UUID
    let sapCustomerCode: String
    let nameAr: String
    let nameEn: String
    let category: String
    let addressAr: String
    let addressEn: String
    let latitude: Double
    let longitude: Double
    let creditLimit: Double
    var currentDebt: Double
    let allowedPaymentMethods: [PaymentMethod]
    let routeDay: String
    let visitSequence: Int
    var visitStatus: VisitStatus
    var isGoldenCustomer: Bool
    
    var availableCredit: Double {
        max(0, creditLimit - currentDebt)
    }
}

struct Material: Identifiable, Codable {
    let id: UUID
    let sapMaterialCode: String
    let nameAr: String
    let nameEn: String
    let brand: String
    let category: String
    let baseUoM: String       // e.g., "PC"
    let salesUoM: String      // e.g., "CS" (Case)
    let uomConversionFactor: Double // e.g., 24 PC per CS
    let casePrice: Double
    let vatRate: Double       // e.g., 0.14 (14%)
    let barcode: String
    let promoDiscountPct: Double // Automatic promo %
}

struct VanStockItem: Identifiable, Codable {
    var id: String { materialCode }
    let materialCode: String
    let nameAr: String
    let nameEn: String
    var openingCases: Double
    var loadedCases: Double
    var soldCases: Double
    var returnedSaleableCases: Double
    var returnedDamagedCases: Double
    
    var currentAvailableCases: Double {
        openingCases + loadedCases - soldCases + returnedSaleableCases
    }
}

struct OpenInvoice: Identifiable, Codable {
    var id: String { invoiceNumber }
    let invoiceNumber: String
    let customerCode: String
    let postingDate: String
    let dueDate: String
    let overdueDays: Int
    let originalAmount: Double
    var remainingAmount: Double
}

struct SalesDocumentItem: Identifiable, Codable {
    let id: UUID
    let materialCode: String
    let materialNameAr: String
    let materialNameEn: String
    let qty: Double
    let uom: String
    let unitPrice: Double
    let discountAmount: Double
    let vatAmount: Double
    let lineTotal: Double
    let isFreeGood: Bool
}

struct SalesDocument: Identifiable, Codable {
    let localUUID: UUID
    var id: UUID { localUUID }
    var sapDocNumber: String?
    let docType: SalesDocType
    let customerCode: String
    let customerNameAr: String
    let paymentMethod: PaymentMethod
    let subtotal: Double
    let discountTotal: Double
    let vatTotal: Double
    let grandTotal: Double
    let returnReason: ReturnReasonCode?
    let createdAt: Date
    let gpsLat: Double
    let gpsLng: Double
    var syncStatus: SyncStatus
    let items: [SalesDocumentItem]
}

struct CollectionReceipt: Identifiable, Codable {
    let localUUID: UUID
    var id: UUID { localUUID }
    var sapDocNumber: String?
    let customerCode: String
    let customerNameAr: String
    let paymentType: PaymentMethod
    let amount: Double
    let chequeNumber: String?
    let bankName: String?
    let chequeDueDate: String?
    let allocatedInvoices: [String: Double]
    let createdAt: Date
    var syncStatus: SyncStatus
}

struct DispatchedDeliveryOrder: Identifiable, Codable {
    var id: String { sapOrderNumber }
    let sapOrderNumber: String
    let customerCode: String
    let customerNameAr: String
    let items: [SalesDocumentItem]
    let totalAmount: Double
    var isDelivered: Bool
}

struct OutboxEvent: Identifiable, Codable {
    let eventUUID: UUID
    var id: UUID { eventUUID }
    let entityType: String
    let entityLocalUUID: UUID
    let endpoint: String
    let httpMethod: String
    let payloadJSON: String
    var retryCount: Int
    let createdAt: Date
    var lastError: String?
    var status: SyncStatus
}
