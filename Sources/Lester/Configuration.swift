import Foundation

/// Configuration options for the network traffic inspector.
public struct LesterConfiguration: Sendable {
    /// Whether to print captured requests to the Xcode console.
    public var consoleLoggingEnabled: Bool

    /// Maximum number of request records to keep in memory.
    public var maxRecords: Int

    /// URL substrings to ignore. Any request whose URL contains one of these strings will be skipped.
    public var ignoredURLPatterns: [String]

    public init(
        consoleLoggingEnabled: Bool = false,
        maxRecords: Int = 500,
        ignoredURLPatterns: [String] = []
    ) {
        self.consoleLoggingEnabled = consoleLoggingEnabled
        self.maxRecords = maxRecords
        self.ignoredURLPatterns = ignoredURLPatterns
    }
}
