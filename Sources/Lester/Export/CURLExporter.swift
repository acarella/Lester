import Foundation

/// Generates cURL commands from captured request records.
public enum CURLExporter {
    /// Generate a cURL command string for the given request record.
    public static func export(_ record: RequestRecord) -> String {
        var components: [String] = ["curl"]

        // Method
        if record.method != "GET" {
            components.append("-X \(record.method)")
        }

        // URL
        components.append(escapeShell(record.url.absoluteString))

        // Headers
        for (key, value) in record.requestHeaders.sorted(by: { $0.key < $1.key }) {
            components.append("-H \(escapeShell("\(key): \(value)"))")
        }

        // Body
        if let body = record.requestBody, let bodyString = String(data: body, encoding: .utf8) {
            components.append("-d \(escapeShell(bodyString))")
        }

        return components.joined(separator: " \\\n  ")
    }

    /// Escape a string for safe use in a shell command.
    private static func escapeShell(_ value: String) -> String {
        let escaped = value
            .replacingOccurrences(of: "'", with: "'\\''")
        return "'\(escaped)'"
    }
}
