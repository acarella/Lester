import SwiftUI

/// Displays a request or response body with appropriate formatting.
struct BodyView: View {
    let data: Data?
    let contentType: String?

    @State private var copied = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let data {
                if isJSON {
                    jsonView(data)
                } else if isImage {
                    imageView(data)
                } else if let text = String(data: data, encoding: .utf8) {
                    textView(text)
                } else {
                    binaryView(data)
                }
            } else {
                Text("No body")
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Views

    private func jsonView(_ data: Data) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            copyButton(text: prettyJSON(data) ?? String(data: data, encoding: .utf8) ?? "")

            ScrollView(.horizontal, showsIndicators: true) {
                Text(prettyJSON(data) ?? String(data: data, encoding: .utf8) ?? "Invalid JSON")
                    .font(.caption.monospaced())
                    .textSelection(.enabled)
            }
            .padding()
            .background(Color.secondary.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    private func imageView(_ data: Data) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            #if os(iOS)
            if let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxHeight: 300)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            #elseif os(macOS)
            if let nsImage = NSImage(data: data) {
                Image(nsImage: nsImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxHeight: 300)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            #endif
            Text(RequestRecord.formatBytes(data.count))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func textView(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            copyButton(text: text)

            Text(text)
                .font(.caption.monospaced())
                .textSelection(.enabled)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.secondary.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    private func binaryView(_ data: Data) -> some View {
        Text("Binary data (\(RequestRecord.formatBytes(data.count)))")
            .font(.caption.monospaced())
            .foregroundStyle(.secondary)
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.secondary.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func copyButton(text: String) -> some View {
        Button {
            #if os(iOS)
            UIPasteboard.general.string = text
            #elseif os(macOS)
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(text, forType: .string)
            #endif
            copied = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { copied = false }
        } label: {
            Label(copied ? "Copied!" : "Copy", systemImage: copied ? "checkmark" : "doc.on.doc")
                .font(.caption)
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
    }

    // MARK: - Helpers

    private var isJSON: Bool {
        if let ct = contentType?.lowercased(), ct.contains("json") { return true }
        guard let data else { return false }
        return (try? JSONSerialization.jsonObject(with: data)) != nil
    }

    private var isImage: Bool {
        guard let ct = contentType?.lowercased() else { return false }
        return ct.contains("image/")
    }

    private func prettyJSON(_ data: Data) -> String? {
        guard let obj = try? JSONSerialization.jsonObject(with: data) else { return nil }
        guard let pretty = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]) else { return nil }
        return String(data: pretty, encoding: .utf8)
    }
}
