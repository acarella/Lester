import Foundation

/// Logs completed requests to the Xcode console.
internal enum ConsoleLogger {
    /// Log a completed request record.
    /// Format: [Lester] {icon} {statusCode} {method} {path} ({duration}ms) ← {responseSize}
    static func log(_ record: RequestRecord) {
        let icon = record.statusIcon
        let status = record.statusCode.map { "\($0)" } ?? "???"
        let method = record.method
        let path = record.path
        let duration = record.durationMilliseconds.map { "\($0)ms" } ?? "—"
        let size = RequestRecord.formatBytes(record.responseBodySize)

        print("[Lester] \(icon) \(status) \(method) \(path) (\(duration)) ← \(size)")
    }
}
