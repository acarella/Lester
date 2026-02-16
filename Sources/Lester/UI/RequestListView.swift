import SwiftUI

/// Main list view showing all captured network requests.
public struct RequestListView: View {
    @ObservedObject private var store = RecordStore.shared
    @State private var searchText = ""
    @State private var selectedMethod: String? = nil
    @State private var selectedStatusRange: SearchFilterBar.StatusRange? = nil
    @State private var consoleEnabled = NetworkInterceptor.configuration.consoleLoggingEnabled

    private var filteredRecords: [RequestRecord] {
        store.records.filter { record in
            // Search text filter
            if !searchText.isEmpty {
                let query = searchText.lowercased()
                let matchesURL = record.url.absoluteString.lowercased().contains(query)
                let matchesMethod = record.method.lowercased().contains(query)
                let matchesStatus = record.statusCode.map { "\($0)".contains(query) } ?? false
                if !matchesURL && !matchesMethod && !matchesStatus {
                    return false
                }
            }

            // Method filter
            if let method = selectedMethod, record.method != method {
                return false
            }

            // Status range filter
            if let range = selectedStatusRange {
                switch range {
                case .success:
                    if !record.isSuccess { return false }
                case .clientError:
                    if !record.isClientError { return false }
                case .serverError:
                    if !record.isServerError { return false }
                case .error:
                    if record.error == nil { return false }
                }
            }

            return true
        }
    }

    public var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                SearchFilterBar(
                    searchText: $searchText,
                    selectedMethod: $selectedMethod,
                    selectedStatusRange: $selectedStatusRange
                )
                .padding(.vertical, 8)

                if filteredRecords.isEmpty {
                    ContentUnavailableView {
                        Label("No Requests", systemImage: "network.slash")
                    } description: {
                        Text("No requests captured yet.")
                    }
                    .frame(maxHeight: .infinity)
                } else {
                    List(filteredRecords) { record in
                        NavigationLink(value: record.id) {
                            RequestRowView(record: record)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Network Inspector")
            .navigationDestination(for: UUID.self) { recordID in
                if let record = store.records.first(where: { $0.id == recordID }) {
                    RequestDetailView(record: record)
                }
            }
            .searchable(text: $searchText, prompt: "Search URL, method, or status")
            .toolbar {
                ToolbarItemGroup(placement: .automatic) {
                    Button {
                        consoleEnabled.toggle()
                        NetworkInterceptor.configuration.consoleLoggingEnabled = consoleEnabled
                    } label: {
                        Image(systemName: consoleEnabled ? "terminal.fill" : "terminal")
                    }
                    .help(consoleEnabled ? "Disable console logging" : "Enable console logging")

                    Button(role: .destructive) {
                        store.clear()
                    } label: {
                        Image(systemName: "trash")
                    }
                    .help("Clear all records")
                }
            }
        }
    }
}

/// A single row in the request list.
private struct RequestRowView: View {
    let record: RequestRecord

    var body: some View {
        HStack(spacing: 8) {
            Text(record.statusIcon)
                .font(.caption)

            Text(record.method)
                .font(.caption.monospaced().bold())
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(methodColor.opacity(0.15))
                .foregroundStyle(methodColor)
                .clipShape(RoundedRectangle(cornerRadius: 4))

            VStack(alignment: .leading, spacing: 2) {
                Text(record.path)
                    .font(.subheadline.monospaced())
                    .lineLimit(1)
                Text(record.host)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                if let statusCode = record.statusCode {
                    Text("\(statusCode)")
                        .font(.caption.monospaced().bold())
                        .foregroundStyle(record.isSuccess ? .green : (record.isClientError ? .orange : .red))
                }
                HStack(spacing: 4) {
                    if let ms = record.durationMilliseconds {
                        Text("\(ms)ms")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    if record.responseBodySize > 0 {
                        Text(RequestRecord.formatBytes(record.responseBodySize))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(.vertical, 2)
    }

    private var methodColor: Color {
        switch record.method {
        case "GET": return .green
        case "POST": return .blue
        case "PUT": return .orange
        case "DELETE": return .red
        case "PATCH": return .purple
        default: return .gray
        }
    }
}
