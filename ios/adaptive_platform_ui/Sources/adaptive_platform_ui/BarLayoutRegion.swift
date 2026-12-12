import UIKit
import ObjectiveC

/// The bar layout region of iOS 27.1 (`UIView.LayoutRegion.bar(onEdge:extent:)`)
/// reached through the Objective-C runtime, so the plugin still compiles with
/// the iOS 26 SDK, where the Swift API does not exist yet. Every call returns
/// nil below iOS 27.1 or when the runtime lacks the selectors.
enum BarLayoutRegion {
    private static func region(edge: UIRectEdge, extent: CGFloat) -> NSObject? {
        guard #available(iOS 27.1, *),
              let cls = NSClassFromString("UIViewLayoutRegion") else { return nil }
        let sel = NSSelectorFromString("layoutRegionForBarOnEdge:extent:")
        guard let method = class_getClassMethod(cls, sel) else { return nil }
        typealias Fn = @convention(c) (AnyClass, Selector, UInt, CGFloat) -> NSObject?
        let fn = unsafeBitCast(method_getImplementation(method), to: Fn.self)
        return fn(cls, sel, edge.rawValue, extent)
    }

    /// The layout guide of a bar `extent` points deep on `edge` of `view`.
    static func layoutGuide(in view: UIView, edge: UIRectEdge, extent: CGFloat) -> UILayoutGuide? {
        guard let region = region(edge: edge, extent: extent) else { return nil }
        let sel = NSSelectorFromString("layoutGuideForLayoutRegion:")
        guard view.responds(to: sel) else { return nil }
        return view.perform(sel, with: region)?.takeUnretainedValue() as? UILayoutGuide
    }

    /// The edge insets of a bar `extent` points deep on `edge` of `view`.
    static func edgeInsets(in view: UIView, edge: UIRectEdge, extent: CGFloat) -> UIEdgeInsets? {
        guard let region = region(edge: edge, extent: extent) else { return nil }
        let sel = NSSelectorFromString("edgeInsetsForLayoutRegion:")
        guard let method = class_getInstanceMethod(type(of: view), sel) else { return nil }
        typealias Fn = @convention(c) (UIView, Selector, NSObject) -> UIEdgeInsets
        let fn = unsafeBitCast(method_getImplementation(method), to: Fn.self)
        return fn(view, sel, region)
    }
}
