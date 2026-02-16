import SwiftUI

/// Detailed view for a single captured request.
struct RequestDetailView: View {
    let record: RequestRecord

    enum DetailTab: String, CaseIterable {
        case overview = "Overview"
        case request = "Request"
        case response = "Response"
        case export = "Export"
    }

    @State private var selectedTab: DetailTab = .overview

    var body: some View {
        VStack(spacing: 0) {
            Picker("Section", selection: $selectedTab) {
                ForEach(DetailTab.allCases, id: \.self) { tab in
                    Text(tab.rawValue).tag(tab)
                }
            }
            .pickerStyle(.segmented)
            .padding()

            ScrollView {
                switch selectedTab {
                case .overview:
                    overviewSection
                case .request:
                    requestSection
                case .response:
                    responseSection
                case .export:
                    exportSection
                }
            }
        }
        .navigationTitle(record.path)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    // MARK: - Overview

    private var overviewSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            DetailRow(label: "Method", value: record.method)
            DetailRow(label: "URL", value: record.url.absoluteString)

            if let statusCode = record.statusCode {
                DetailRow(label: "Status", value: "\(record.statusIcon) \(statusCode)")
            }

            if let ms = record.durationMilliseconds {
                DetailRow(label: "Duration", value: "\(ms)ms")
            }

            DetailRow(label: "Started", value: record.startedAt.formatted(.dateTime))

            if let completed = record.completedAt {
                DetailRow(label: "Completed", value: completed.formatted(.dateTime))
            }

            DetailRow(label: "Request Size", value: RequestRecord.formatBytes(record.requestBodySize))
            DetailRow(label: "Response Size", value: RequestRecord.formatBytes(record.responseBodySize))

            if let error = record.error {
                DetailRow(label: "Error", value: error)
            }
        }
        .padding()
    }

    // MARK: - Request

    private var requestSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            if !record.requestHeaders.isEmpty {
                Text("Headers")
                    .font(.headline)
                HeadersView(headers: record.requestHeaders)
            }

            if record.requestBody != nil {
                Text("Body")
                    .font(.headline)
                BodyView(data: record.requestBody, contentType: record.requestHeaders["Content-Type"])
            }

            if record.requestHeaders.isEmpty && record.requestBody == nil {
                Text("No request headers or body.")
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
    }

    // MARK: - Response

    private var responseSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let headers = record.responseHeaders, !headers.isEmpty {
                Text("Headers")
                    .font(.headline)
                HeadersView(headers: headers)
            }

            if record.responseBody != nil {
                Text("Body")
                    .font(.headline)
                BodyView(data: record.responseBody, contentType: record.responseContentType)
            }

            if !record.isComplete {
                Text("Request in progress…")
                    .foregroundStyle(.secondary)
            } else if record.responseHeaders == nil && record.responseBody == nil {
                Text("No response data.")
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
    }

    // MARK: - Export

    private var exportSection: some View {
        VStack(spacing: 16) {
            // Copy as cURL
            Button {
                let curl = CURLExporter.export(record)
                #if os(iOS)
                UIPasteboard.general.string = curl
                #elseif os(macOS)
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(curl, forType: .string)
                #endif
            } label: {
                Label("Copy as cURL", systemImage: "doc.on.doc")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)

            // Export JSON
            if let jsonData = JSONExporter.export(record) {
                ShareLink(
                    item: jsonData,
                    preview: SharePreview("Request Export", image: Image(systemName: "doc.text"))
                ) {
                    Label("Export as JSON", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }

            // Show cURL preview
            VStack(alignment: .leading, spacing: 8) {
                Text("cURL Preview")
                    .font(.headline)
                Text(CURLExporter.export(record))
                    .font(.caption.monospaced())
                    .textSelection(.enabled)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.secondary.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
        .padding()
    }
}

/// A labeled row for the detail overview.
private struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.body.monospaced())
                .textSelection(.enabled)
        }
    }
}
