import SwiftUI

/// Filter bar for searching and filtering network requests.
struct SearchFilterBar: View {
    @Binding var searchText: String
    @Binding var selectedMethod: String?
    @Binding var selectedStatusRange: StatusRange?

    enum StatusRange: String, CaseIterable {
        case success = "2xx"
        case clientError = "4xx"
        case serverError = "5xx"
        case error = "Error"
    }

    private let methods = ["GET", "POST", "PUT", "DELETE", "PATCH"]

    var body: some View {
        VStack(spacing: 8) {
            // Method filter pills
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    FilterPill(title: "All", isSelected: selectedMethod == nil) {
                        selectedMethod = nil
                    }
                    ForEach(methods, id: \.self) { method in
                        FilterPill(title: method, isSelected: selectedMethod == method) {
                            selectedMethod = selectedMethod == method ? nil : method
                        }
                    }

                    Divider().frame(height: 20)

                    FilterPill(title: "All", isSelected: selectedStatusRange == nil) {
                        selectedStatusRange = nil
                    }
                    ForEach(StatusRange.allCases, id: \.self) { range in
                        FilterPill(title: range.rawValue, isSelected: selectedStatusRange == range) {
                            selectedStatusRange = selectedStatusRange == range ? nil : range
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

private struct FilterPill: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(isSelected ? Color.accentColor : Color.secondary.opacity(0.15))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
