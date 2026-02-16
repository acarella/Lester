import Foundation
import Combine

/// Internal store for captured network request records.
@MainActor
internal final class RecordStore: ObservableObject {
    static let shared = RecordStore()

    @Published var records: [RequestRecord] = []

    var maxRecords: Int = 500

    private init() {}

    func add(_ record: RequestRecord) {
        records.insert(record, at: 0)
        trimIfNeeded()
    }

    func update(_ record: RequestRecord) {
        if let index = records.firstIndex(where: { $0.id == record.id }) {
            records[index] = record
        }
    }

    func clear() {
        records.removeAll()
    }

    private func trimIfNeeded() {
        if records.count > maxRecords {
            records = Array(records.prefix(maxRecords))
        }
    }
}
