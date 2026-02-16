import SwiftUI

/// Lester — In-app network traffic inspector.
///
/// Use `Lester.start()` to begin capturing requests on URLSession.shared,
/// or `Lester.captureAllSessions()` to intercept all URLSession instances.
public enum Lester {

    /// Start capturing network requests on URLSession.shared.
    ///
    /// Registers the network interceptor with the default URL loading system.
    public static func start(configuration: LesterConfiguration = .init()) {
        applyConfiguration(configuration)
        NetworkInterceptor.isActive = true
        URLProtocol.registerClass(NetworkInterceptor.self)
    }

    /// Start capturing requests from ALL URLSession instances.
    ///
    /// Uses Objective-C runtime swizzling to inject the interceptor into
    /// `URLSessionConfiguration.default` and `.ephemeral`.
    /// Falls back to basic `start()` on platforms without ObjC runtime.
    public static func captureAllSessions(configuration: LesterConfiguration = .init()) {
        applyConfiguration(configuration)
        NetworkInterceptor.isActive = true
        URLProtocol.registerClass(NetworkInterceptor.self)

        #if canImport(ObjectiveC)
        SessionCapture.install()
        #endif
    }

    /// Stop capturing network requests and restore original behavior.
    public static func stop() {
        NetworkInterceptor.isActive = false
        URLProtocol.unregisterClass(NetworkInterceptor.self)

        #if canImport(ObjectiveC)
        SessionCapture.uninstall()
        #endif
    }

    /// Whether the interceptor is currently active.
    public static var isCapturing: Bool {
        NetworkInterceptor.isActive
    }

    /// All captured request records (most recent first).
    @MainActor
    public static var records: [RequestRecord] {
        RecordStore.shared.records
    }

    /// Clear all captured records.
    @MainActor
    public static func clear() {
        RecordStore.shared.clear()
    }

    /// A SwiftUI view that presents the full network inspector UI.
    @MainActor
    public static var inspectorView: some View {
        RequestListView()
    }

    // MARK: - Private

    private static func applyConfiguration(_ configuration: LesterConfiguration) {
        NetworkInterceptor.configuration = configuration
        Task { @MainActor in
            RecordStore.shared.maxRecords = configuration.maxRecords
        }
    }
}
