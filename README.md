# Almonairy Field Sales — Multi-Role iOS Super-App (Swift 6 / SwiftUI)

Production-ready, offline-first iOS client designed for **Almonairy Holding** to replace legacy handheld SFA terminals and integrate directly with **SAP S/4HANA Private Cloud** via **SAP BTP Integration Suite (OData V4)**.

## Supported Business Processes (Al Monairy To-Be V1.0)
- **HH01 — Start/End of Day & Delta Sync:** OAuth2 login, biometric quick-unlock, shift open/close with GPS check-in, delta master data download, and FIFO outbox upload.
- **RT01 — Van Load Request:** Request SKUs from plant warehouse, track supervisor/WM approval, and update real-time Van Stock Ledger (`رصيد السيارة`).
- **RT02 — Direct Van Sales & Invoicing:** Journey plan visit execution, mandatory/optional step enforcement, dual UoM (`Case` / `Piece`) catalog, automated promotions/VAT, stock & credit guardrails, and thermal receipt formatting.
- **RT03 — Customer Returns:** Direct returns & return orders with mandatory reason codes (`Unsold`, `Damaged`, `Expired`) routing stock to saleable or virtual damage bins.
- **RT04 — Customer AR & Collections:** Real-time credit limit & open invoice visibility, invoice-level settlement or FIFO lump-sum allocation (`سداد دفعة`), Cash & Cheque capture.
- **PS01 — Pre-Sales Order Capture:** Sales order creation without deducting van stock, central ATP check, and SAP order status tracking.
- **DIS02 — Delivery Execution:** Dispatched trip execution, quantity adjustment, order-to-invoice conversion, and POD/payment collection.

## How to Open in Xcode
1. Open **Xcode 16+** on macOS.
2. Create a new **iOS App** project (`Product Name: AlmonairyFieldSales`, `Interface: SwiftUI`, `Language: Swift`, `Minimum Deployment: iOS 17.0`).
3. Drag and drop the `Sources/` and `Resources/` folders into your Xcode project navigator (select *Copy items if needed* and *Create groups*).
4. Add `NSLocationWhenInUseUsageDescription` and `NSCameraUsageDescription` to your target's `Info.plist`.
5. Configure your SAP BTP Integration Suite base URL and OAuth2 credentials in `Sources/Core/Network/SAPEnvironmentConfig.swift`.
6. Build & Run (`Cmd + R`) on an iPhone simulator or physical iPhone. The app includes a built-in **Demo Seed Mode** so you can test all 3 roles immediately offline without waiting for live SAP endpoints.
