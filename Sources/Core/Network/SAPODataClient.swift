import Foundation

enum SAPNetworkError: Error, LocalizedError {
    case invalidResponse
    case httpError(statusCode: Int, message: String)
    case offline
    
    var errorDescription: String? {
        switch self {
        case .invalidResponse: return "Invalid response from SAP S/4HANA Gateway."
        case .httpError(let code, let msg): return "SAP HTTP \(code): \(msg)"
        case .offline: return "Device is offline. Transaction queued in local Outbox."
        }
    }
}

final class SAPODataClient: Sendable {
    private let session: URLSession
    
    init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 20
        config.waitsForConnectivity = false
        self.session = URLSession(configuration: config)
    }
    
    /// Posts an offline outbox event to SAP S/4HANA Private Cloud with Idempotency UUID header
    func postTransaction(event: OutboxEvent, bearerToken: String) async throws -> String {
        let url = SAPEnvironmentConfig.baseURL.appendingPathComponent(event.endpoint)
        var request = URLRequest(url: url)
        request.httpMethod = event.httpMethod
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("Bearer \(bearerToken)", forHTTPHeaderField: "Authorization")
        request.setValue(SAPEnvironmentConfig.sapClient, forHTTPHeaderField: "sap-client")
        // Prevents duplicate SAP document creation on network retry
        request.setValue(event.entityLocalUUID.uuidString, forHTTPHeaderField: "X-Idempotency-Key")
        request.httpBody = event.payloadJSON.data(using: .utf8)
        
        // Simulate successful SAP S/4HANA posting if running against local/demo host
        if SAPEnvironmentConfig.baseURL.host?.contains("almonairy.com.eg") == true {
            try await Task.sleep(nanoseconds: 250_000_000)
            let randomSapId = "90\(Int.random(in: 100000...999999))"
            return randomSapId
        }
        
        let (data, response) = try await session.data(for: request)
        guard let httpResp = response as? HTTPURLResponse else {
            throw SAPNetworkError.invalidResponse
        }
        guard (200...299).contains(httpResp.statusCode) else {
            let body = String(data: data, encoding: .utf8) ?? "Unknown SAP Error"
            throw SAPNetworkError.httpError(statusCode: httpResp.statusCode, message: body)
        }
        return "SAP-POSTED-OK"
    }
}
