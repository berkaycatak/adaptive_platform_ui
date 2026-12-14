import Flutter
import UIKit

/// Main plugin class for Adaptive Platform UI
/// Registers platform views and handles plugin lifecycle
public class AdaptivePlatformUiPlugin: NSObject, FlutterPlugin {

    public static func register(with registrar: FlutterPluginRegistrar) {
        // Initialize iOS 26+ Native Tab Bar Manager
        if #available(iOS 26.0, *) {
            iOS26NativeTabBarManager.shared.setup(messenger: registrar.messenger())
        }

        // NativeRootTabBar: a real UITabBarController that holds the Flutter view
        if #available(iOS 27.0, *) {
            NativeRootTabBarController.register(with: registrar)
        }

        // Register iOS 26 Button platform view factory
        let ios26ButtonFactory = iOS26ButtonViewFactory(messenger: registrar.messenger())
        registrar.register(
            ios26ButtonFactory,
            withId: "adaptive_platform_ui/ios26_button"
        )

        // Register iOS 26 Switch platform view factory
        let ios26SwitchFactory = iOS26SwitchViewFactory(messenger: registrar.messenger())
        registrar.register(
            ios26SwitchFactory,
            withId: "adaptive_platform_ui/ios26_switch"
        )

        // Register iOS 26 Slider platform view factory
        let ios26SliderFactory = iOS26SliderViewFactory(messenger: registrar.messenger())
        registrar.register(
            ios26SliderFactory,
            withId: "adaptive_platform_ui/ios26_slider"
        )

        // Register iOS 26 SegmentedControl platform view factory
        let ios26SegmentedControlFactory = iOS26SegmentedControlViewFactory(messenger: registrar.messenger())
        registrar.register(
            ios26SegmentedControlFactory,
            withId: "adaptive_platform_ui/ios26_segmented_control"
        )

        // Register iOS 26 AlertDialog platform view factory
        let ios26AlertDialogFactory = iOS26AlertDialogViewFactory(messenger: registrar.messenger())
        registrar.register(
            ios26AlertDialogFactory,
            withId: "adaptive_platform_ui/ios26_alert_dialog"
        )

        // Register iOS 26 PopupMenuButton platform view factory
        let ios26PopupMenuButtonFactory = iOS26PopupMenuButtonViewFactory(messenger: registrar.messenger())
        registrar.register(
            ios26PopupMenuButtonFactory,
            withId: "adaptive_platform_ui/ios26_popup_menu_button"
        )

        // Register iOS 26 ContextMenu platform view factory
        let ios26ContextMenuFactory = iOS26ContextMenuViewFactory(messenger: registrar.messenger())
        registrar.register(
            ios26ContextMenuFactory,
            withId: "adaptive_platform_ui/ios26_context_menu"
        )

        // Register iOS 26 TabBar platform view factory.
        // With the default (eager) policy the engine holds the UITabBar's touches
        // until the Dart gesture arena accepts them, which arrives asynchronously.
        // A quick tap ends before that and the tab bar drops it, so only a
        // press-and-drag switches tabs. "Do not block" hands the touches to the
        // tab bar right away (flutter/flutter#175099).
        let ios26TabBarFactory = iOS26TabBarViewFactory(messenger: registrar.messenger())
        registrar.register(
            ios26TabBarFactory,
            withId: "adaptive_platform_ui/ios26_tab_bar",
            gestureRecognizersBlockingPolicy: doNotBlockGesturePolicy
        )

        // Register iOS 26 Toolbar platform view factory
        let ios26ToolbarFactory = iOS26ToolbarFactory(messenger: registrar.messenger())
        registrar.register(
            ios26ToolbarFactory,
            withId: "adaptive_platform_ui/ios26_toolbar"
        )

        // Register iOS 26 Blur View platform view factory
        let ios26BlurViewFactory = iOS26BlurViewFactory(messenger: registrar.messenger())
        registrar.register(
            ios26BlurViewFactory,
            withId: "adaptive_platform_ui/ios26_blur_view"
        )

        // Register the Liquid Glass capsule used by the iPhone Duo trailing bar
        let ios26GlassCapsuleFactory = iOS26GlassCapsuleFactory(messenger: registrar.messenger())
        registrar.register(
            ios26GlassCapsuleFactory,
            withId: "adaptive_platform_ui/ios26_glass_capsule"
        )

        // iPhone Duo: where the system puts its vertical bar (iOS 27.1)
        let verticalBarEdgeChannel = FlutterEventChannel(
            name: "adaptive_platform_ui/vertical_bar_edge",
            binaryMessenger: registrar.messenger()
        )
        verticalBarEdgeChannel.setStreamHandler(VerticalBarEdgeStreamHandler(registrar: registrar))

        // iPhone Duo: where the system puts a top bar, in the status island's row (iOS 27.1)
        let topBarChannel = FlutterEventChannel(
            name: "adaptive_platform_ui/top_bar",
            binaryMessenger: registrar.messenger()
        )
        topBarChannel.setStreamHandler(TopBarStreamHandler(registrar: registrar))
    }

    /// `FlutterPlatformViewGestureRecognizersBlockingPolicyDoNotBlockGesture`,
    /// added in Flutter 3.47. It is spelled by its raw value (Eager = 0,
    /// WaitUntilTouchesEnded = 1, DoNotBlockGesture = 2) so the plugin still
    /// compiles against older Flutter headers, which do not declare it. An older
    /// engine does not know the value: it still delays the touches as before
    /// and never blocks them.
    private static let doNotBlockGesturePolicy =
        FlutterPlatformViewGestureRecognizersBlockingPolicy(rawValue: 2)
}
