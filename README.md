# Lester

**An in-app network traffic inspector for iOS and macOS.**

> *"All the pieces matter."*
> — Det. Lester Freamon

---

Lester is a lightweight, drop-in network traffic inspector built with SwiftUI. Think Charles Proxy or Proxyman, but living inside your app. Intercept, inspect, search, and export every HTTP request your app makes — right from a built-in inspector view.

## Features

- 🔍 **Intercept** all HTTP/HTTPS traffic via `URLProtocol`
- 🌐 **Capture all sessions** with optional method-swizzling mode
- 📋 **Inspect** request/response headers, bodies, timing, and status codes
- 🎨 **SwiftUI inspector** with search, filtering, and detail views
- 📤 **Export** as cURL commands or JSON
- 🖨️ **Console logging** with compact, readable output
- 📱 **iOS 17+** and **macOS 14+**

## Installation

### Swift Package Manager

Add Lester to your project via SPM:

```swift
dependencies: [
    .package(url: "https://github.com/acarella/Lester.git", from: "1.0.0")
]
```

Then add `"Lester"` to your target's dependencies.

### CocoaPods

Add Lester to your `Podfile`:

```ruby
pod 'Lester', '~> 1.0'
```

Then run `pod install`.

## Quick Start

### Basic Usage (captures requests on the shared URLSession)

```swift
import Lester

// Start capturing
Lester.start()

// Or with configuration
Lester.start(configuration: LesterConfiguration(
    consoleLoggingEnabled: true,
    maxRecords: 1000,
    ignoredURLPatterns: ["analytics.example.com"]
))
```

### Capture All Sessions (swizzle mode)

```swift
// Captures traffic from ALL URLSession instances, not just the shared session
Lester.captureAllSessions()
```

### Show the Inspector

```swift
struct SettingsView: View {
    @State private var showingInspector = false

    var body: some View {
        Button("Network Inspector") {
            showingInspector = true
        }
        .sheet(isPresented: $showingInspector) {
            Lester.inspectorView
        }
    }
}
```

### Access Records Programmatically

```swift
let records = Lester.records
let isActive = Lester.isCapturing
Lester.clear()
Lester.stop()
```

## Configuration

| Option | Default | Description |
|---|---|---|
| `consoleLoggingEnabled` | `false` | Print captured requests to Xcode console |
| `maxRecords` | `500` | Maximum number of records to keep in memory |
| `ignoredURLPatterns` | `[]` | URL substrings to ignore (e.g. analytics, logging endpoints) |

## How It Works

Lester uses a `URLProtocol` subclass to intercept network requests. In basic mode, it registers with `URLSession.shared`. In swizzle mode (`captureAllSessions`), it injects itself into all `URLSessionConfiguration` instances via Objective-C runtime method swizzling.

Each intercepted request is recorded with full request/response details, timing information, and metadata. The SwiftUI inspector provides a searchable, filterable list with detailed views for each request.

## License

MIT License. See [LICENSE](LICENSE) for details.
