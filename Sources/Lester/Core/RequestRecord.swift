import Foundation

/// A captured HTTP request/response pair with timing and metadata.
public struct RequestRecord: Identifiable, Sendable {
    public let id: UUID
    public let startedAt: Date
    public var completedAt: Date?
    public let method: String
    public let url: URL
    public let requestHeaders: [String: String]
    public let requestBody: Data?

    public var statusCode: Int?
    public var responseHeaders: [String: String]?
    public var responseBody: Data?
    public var error: String?

    public init(
        id: UUID = UUID(),
        startedAt: Date = Date(),
        completedAt: Date? = nil,
        method: String,
        url: URL,
        requestHeaders: [String: String] = [:],
        requestBody: Data? = nil,
        statusCode: Int? = nil,
        responseHeaders: [String: String]? = nil,
        responseBody: Data? = nil,
        error: String? = nil
    ) {
        self.id = id
        self.startedAt = startedAt
        self.completedAt = completedAt
        self.method = method
        self.url = url
        self.requestHeaders = requestHeaders
        self.requestBody = requestBody
        self.statusCode = statusCode
        self.responseHeaders = responseHeaders
        self.responseBody = responseBody
        self.error = error
    }

    // MARK: - Computed Properties

    /// Duration in seconds, or nil if not yet complete.
    public var duration: TimeInterval? {
        guard let completedAt else { return nil }
        return completedAt.timeIntervalSince(startedAt)
    }

    /// Duration formatted in milliseconds.
    public var durationMilliseconds: Int? {
        guard let duration else { return nil }
        return Int(duration * 1000)
    }

    /// Whether the request has completed (has a response or error).
    public var isComplete: Bool {
        completedAt != nil
    }

    /// Whether the status code is in the 200-299 range.
    public var isSuccess: Bool {
        guard let statusCode else { return false }
        return (200...299).contains(statusCode)
    }

    /// Whether the status code is in the 400-499 range.
    public var isClientError: Bool {
        guard let statusCode else { return false }
        return (400...499).contains(statusCode)
    }

    /// Whether the status code is in the 500-599 range.
    public var isServerError: Bool {
        guard let statusCode else { return false }
        return (500...599).contains(statusCode)
    }

    /// Size of the request body in bytes.
    public var requestBodySize: Int {
        requestBody?.count ?? 0
    }

    /// Size of the response body in bytes.
    public var responseBodySize: Int {
        responseBody?.count ?? 0
    }

    /// The host component of the URL.
    public var host: String {
        url.host() ?? url.host ?? ""
    }

    /// The path component of the URL.
    public var path: String {
        let p = url.path()
        return p.isEmpty ? "/" : p
    }

    /// A status icon representing the current state of the request.
    public var statusIcon: String {
        if error != nil { return "❌" }
        guard statusCode != nil else { return "⏳" }
        if isSuccess { return "✅" }
        if isClientError { return "⚠️" }
        if isServerError { return "❌" }
        return "⚠️"
    }

    /// The request body as a UTF-8 string, if possible.
    public var requestBodyString: String? {
        guard let requestBody else { return nil }
        return String(data: requestBody, encoding: .utf8)
    }

    /// The response body as a UTF-8 string, if possible.
    public var responseBodyString: String? {
        guard let responseBody else { return nil }
        return String(data: responseBody, encoding: .utf8)
    }

    /// The response body pretty-printed as JSON, if it is valid JSON.
    public var prettyPrintedResponseJSON: String? {
        guard let responseBody else { return nil }
        guard let json = try? JSONSerialization.jsonObject(with: responseBody) else { return nil }
        guard let prettyData = try? JSONSerialization.data(withJSONObject: json, options: [.prettyPrinted, .sortedKeys]) else { return nil }
        return String(data: prettyData, encoding: .utf8)
    }

    /// The Content-Type of the response, if available.
    public var responseContentType: String? {
        responseHeaders?["Content-Type"] ?? responseHeaders?["content-type"]
    }

    /// Human-readable size string.
    public static func formatBytes(_ bytes: Int) -> String {
        if bytes < 1024 { return "\(bytes) B" }
        if bytes < 1024 * 1024 { return String(format: "%.1f KB", Double(bytes) / 1024.0) }
        return String(format: "%.1f MB", Double(bytes) / (1024.0 * 1024.0))
    }
}
