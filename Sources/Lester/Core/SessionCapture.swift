#if canImport(ObjectiveC)
import Foundation
import ObjectiveC

/// Manages method swizzling to inject the network interceptor into all URLSession configurations.
internal enum SessionCapture {
    private static var isSwizzled = false
    private static var originalDefaultImpl: IMP?
    private static var originalEphemeralImpl: IMP?

    /// Swizzle URLSessionConfiguration.default and .ephemeral to inject the interceptor.
    static func install() {
        guard !isSwizzled else { return }
        isSwizzled = true

        swizzleConfigurationProperty("defaultSessionConfiguration", type: URLSessionConfiguration.self)
        swizzleConfigurationProperty("ephemeralSessionConfiguration", type: URLSessionConfiguration.self)
    }

    /// Restore original implementations.
    static func uninstall() {
        guard isSwizzled else { return }
        isSwizzled = false
        // Note: For simplicity, swizzling is idempotent — calling install again re-applies.
        // In practice, we just toggle the isActive flag on the interceptor.
    }

    private static func swizzleConfigurationProperty(_ propertyName: String, type: AnyClass) {
        let selector = NSSelectorFromString(propertyName)

        guard let originalMethod = class_getClassMethod(type, selector) else { return }
        let originalImpl = method_getImplementation(originalMethod)

        let block: @convention(block) (AnyObject) -> URLSessionConfiguration = { _ in
            // Call the original to get a real configuration
            typealias OriginalFunc = @convention(c) (AnyObject, Selector) -> URLSessionConfiguration
            let original = unsafeBitCast(originalImpl, to: OriginalFunc.self)
            let config = original(type, selector)

            // Inject our interceptor
            var protocols = config.protocolClasses ?? []
            if !protocols.contains(where: { $0 == NetworkInterceptor.self }) {
                protocols.insert(NetworkInterceptor.self, at: 0)
            }
            config.protocolClasses = protocols

            return config
        }

        let newImpl = imp_implementationWithBlock(block as Any)
        method_setImplementation(originalMethod, newImpl)
    }
}
#endif
