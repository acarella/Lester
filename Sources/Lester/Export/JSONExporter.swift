import Foundation

/// Exports captured request records as JSON.
public enum JSONExporter {
    /// Export a request record as a JSON-formatted Data object.
    public static func export(_ record: RequestRecord) -> Data? {
        var dict: [String: Any] = [
            "url": record.url.absoluteString,
            "method": record.method,
            "timestamp": ISO8601DateFormatter().string(from: record.startedAt),
            "requestHeaders": record.requestHeaders
        ]

        // Request body: text as string, binary as base64
        if let requestBody = record.requestBody {
            if let text = String(data: requestBody, encoding: .utf8) {
                dict["requestBody"] = text
            } else {
                dict["requestBody"] = requestBody.base64EncodedString()
            }
        }

        if let statusCode = record.statusCode {
            dict["statusCode"] = statusCode
        }

        if let responseHeaders = record.responseHeaders {
            dict["responseHeaders"] = responseHeaders
        }

        // Response body: text as string, binary as base64
        if let responseBody = record.responseBody {
            if let text = String(data: responseBody, encoding: .utf8) {
                dict["responseBody"] = text
            } else {
                dict["responseBody"] = responseBody.base64EncodedString()
            }
        }

        if let duration = record.duration {
            dict["duration"] = round(duration * 1000) / 1000 // round to ms precision
        }

        if let error = record.error {
            dict["error"] = error
        }

        return try? JSONSerialization.data(withJSONObject: dict, options: [.prettyPrinted, .sortedKeys])
    }

    /// Export a request record as a JSON string.
    public static func exportString(_ record: RequestRecord) -> String? {
        guard let data = export(record) else { return nil }
        return String(data: data, encoding: .utf8)
    }
}
