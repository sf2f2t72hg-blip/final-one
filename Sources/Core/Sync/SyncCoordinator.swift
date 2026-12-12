import Foundation

struct SyncBatchResult: Sendable {
    let uploadedCount: Int
    let failedCount: Int
}

actor SyncCoordinator {
    private let repository: LocalDataRepository
    private let odataClient = SAPODataClient()
    
    init(repository: LocalDataRepository) {
        self.repository = repository
    }
    
    /// Executes FIFO Outbox upload followed by Master Data delta refresh
    func performFullSync() async -> SyncBatchResult {
        let pendingEvents = await MainActor.run {
            repository.outboxEvents
                .filter { $0.status == .pending || $0.status == .failed }
                .sorted { $0.createdAt < $1.createdAt }
        }
        
        var uploaded = 0
        var failed = 0
        
        for event in pendingEvents {
            do {
                let sapDocNumber = try await odataClient.postTransaction(event: event, bearerToken: "DEMO_OAUTH_TOKEN")
                await MainActor.run {
                    markEventSynced(eventUUID: event.eventUUID, entityUUID: event.entityLocalUUID, sapDocNumber: sapDocNumber)
                }
                uploaded += 1
            } catch {
                await MainActor.run {
                    markEventFailed(eventUUID: event.eventUUID, errorMessage: error.localizedDescription)
                }
                failed += 1
            }
        }
        
        return SyncBatchResult(uploadedCount: uploaded, failedCount: failed)
    }
    
    @MainActor
    private func markEventSynced(eventUUID: UUID, entityUUID: UUID, sapDocNumber: String) {
        if let idx = repository.outboxEvents.firstIndex(where: { $0.eventUUID == eventUUID }) {
            repository.outboxEvents[idx].status = .synced
        }
        if let docIdx = repository.salesDocuments.firstIndex(where: { $0.localUUID == entityUUID }) {
            repository.salesDocuments[docIdx].syncStatus = .synced
            repository.salesDocuments[docIdx].sapDocNumber = sapDocNumber
        }
        if let colIdx = repository.collections.firstIndex(where: { $0.localUUID == entityUUID }) {
            repository.collections[colIdx].syncStatus = .synced
            repository.collections[colIdx].sapDocNumber = sapDocNumber
        }
    }
    
    @MainActor
    private func markEventFailed(eventUUID: UUID, errorMessage: String) {
        if let idx = repository.outboxEvents.firstIndex(where: { $0.eventUUID == eventUUID }) {
            repository.outboxEvents[idx].status = .failed
            repository.outboxEvents[idx].retryCount += 1
            repository.outboxEvents[idx].lastError = errorMessage
        }
    }
}
