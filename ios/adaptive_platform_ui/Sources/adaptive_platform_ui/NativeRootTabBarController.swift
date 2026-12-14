import Flutter
import UIKit

/// Puts the app's one Flutter view inside a real UITabBarController, so the
/// system draws the tab bar. Only a container's tab bar moves into the iPhone
/// Duo vertical bar; a bar drawn inside Flutter never does.
@available(iOS 27.0, *)
final class NativeRootTabBarController: UITabBarController, UITabBarControllerDelegate {
    private let flutterViewController: FlutterViewController
    private let channel: FlutterMethodChannel
    private var tabIds: [String] = []
    private var actionId: String?
    private var itemsById: [String: NSDictionary] = [:]
    private var isHiddenByFlutter = false
    private var unselectedColor: UIColor?

    static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(
            name: "adaptive_platform_ui/native_root_tab_bar",
            binaryMessenger: registrar.messenger()
        )
        var root: NativeRootTabBarController?
        channel.setMethodCallHandler { call, result in
            let args = call.arguments as? [String: Any] ?? [:]
            switch call.method {
            case "setTabs":
                if let root = root {
                    root.update(with: args)
                    return result(nil)
                }
                // With nothing to show, the Flutter view stays the window's root.
                guard !(args["items"] as? [Any] ?? []).isEmpty else { return result(nil) }
                guard let flutterViewController = registrar.viewController as? FlutterViewController,
                      let window = flutterViewController.view.window else {
                    return result(FlutterError(code: "no_window", message: "The Flutter view is not in a window yet", details: nil))
                }
                let controller = NativeRootTabBarController(flutterViewController: flutterViewController, channel: channel)
                controller.update(with: args)
                controller.install(in: window)
                root = controller
                result(nil)
            case "setSelectedIndex":
                root?.selectTab(at: (args["index"] as? NSNumber)?.intValue ?? 0)
                result(nil)
            case "setHidden":
                root?.isHiddenByFlutter = (args["hidden"] as? NSNumber)?.boolValue ?? false
                root?.updateTabBarHidden()
                result(nil)
            default:
                result(FlutterMethodNotImplemented)
            }
        }
    }

    private init(flutterViewController: FlutterViewController, channel: FlutterMethodChannel) {
        self.flutterViewController = flutterViewController
        self.channel = channel
        super.init(nibName: nil, bundle: nil)
        delegate = self
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override var childForStatusBarStyle: UIViewController? { selectedViewController }
    override var childForStatusBarHidden: UIViewController? { selectedViewController }
    override var childForHomeIndicatorAutoHidden: UIViewController? { selectedViewController }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        flutterViewController.supportedInterfaceOrientations
    }

    /// Swapped in once and never swapped back, so Flutter keeps one parent
    /// chain for the rest of the app's life.
    private func install(in window: UIWindow) {
        UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve) {
            window.rootViewController = self
        }
    }

    private func update(with args: [String: Any]) {
        let items = args["items"] as? [[String: Any]] ?? []
        let action = args["action"] as? [String: Any]
        tabIds = items.compactMap { $0["id"] as? String }
        actionId = action?["id"] as? String
        // The colour is baked into each icon, so a new one redraws every tab.
        let unselectedColor = Self.color(args["unselectedItemTint"])
        if unselectedColor != self.unselectedColor {
            self.unselectedColor = unselectedColor
            itemsById.removeAll()
        }

        let flutterViewController = self.flutterViewController
        let newTabs = (items + [action].compactMap { $0 }).compactMap { item -> UITab? in
            guard let id = item["id"] as? String else { return nil }
            let tab = self.tab(forIdentifier: id) ?? UITab(title: "", image: nil, identifier: id) { _ in
                NativeRootTabSlot(flutterViewController: flutterViewController)
            }
            apply(item, to: tab)
            return tab
        }
        if newTabs.map(\.identifier) != tabs.map(\.identifier) {
            setTabs(newTabs, animated: false)
        }

        // Read through KVC so the plugin still builds against SDKs older than 27.0.
        let prominentKey = "prominentTabIdentifier"
        if responds(to: NSSelectorFromString(prominentKey)) {
            setValue(actionId, forKey: prominentKey)
        }

        tabBar.tintColor = Self.color(args["tint"])
        // The iPhone Duo vertical bar reads the tint from the view, not the tab bar.
        view.tintColor = tabBar.tintColor
        for item in items {
            guard let id = item["id"] as? String, let tab = self.tab(forIdentifier: id) else { continue }
            applyBadgeColors(item, to: tab)
        }

        selectTab(at: (args["selectedIndex"] as? NSNumber)?.intValue ?? 0)
        updateTabBarHidden()
    }

    /// Same meaning as the existing tab bar: no colour keeps the system red pill and text.
    private func applyBadgeColors(_ item: [String: Any], to tab: UITab) {
        guard let barItem = tab.viewController?.tabBarItem else { return }
        barItem.badgeColor = Self.color(item["badgeColor"])
        let textColor = Self.color(item["badgeTextColor"])
        let attributes: [NSAttributedString.Key: Any]? = textColor.map { [.foregroundColor: $0] }
        barItem.setBadgeTextAttributes(attributes, for: .normal)
        barItem.setBadgeTextAttributes(attributes, for: .selected)
    }

    /// An ARGB int from Flutter, or nil for the system colour.
    private static func color(_ value: Any?) -> UIColor? {
        guard let argb = (value as? NSNumber)?.intValue else { return nil }
        return UIColor(
            red: CGFloat((argb >> 16) & 0xFF) / 255,
            green: CGFloat((argb >> 8) & 0xFF) / 255,
            blue: CGFloat(argb & 0xFF) / 255,
            alpha: CGFloat((argb >> 24) & 0xFF) / 255
        )
    }

    /// Updates the tab in place, so its page and the Flutter view inside it stay put.
    private func apply(_ item: [String: Any], to tab: UITab) {
        let dictionary = item as NSDictionary
        guard itemsById[tab.identifier] != dictionary else { return }
        itemsById[tab.identifier] = dictionary

        tab.title = item["title"] as? String ?? ""
        tab.badgeValue = item["badge"] as? String

        let filePath = item["filePath"] as? String ?? ""
        let networkUrl = item["networkUrl"] as? String ?? ""
        guard filePath.isEmpty && networkUrl.isEmpty else {
            let avatar = NativeRootTabImages.loadRuntimeImage(filePath: filePath, networkURL: networkUrl)
            tab.image = (avatar ?? UIImage(systemName: "person.crop.circle"))?.withRenderingMode(.alwaysOriginal)
            Self.setSelectedImage(nil, on: tab)
            guard avatar == nil, !networkUrl.isEmpty else { return }
            NativeRootTabImages.fetchNetworkImageIfNeeded(urlString: networkUrl) { [weak self, weak tab] image in
                // The avatar may have changed while this one downloaded.
                guard let self = self, let tab = tab, let image = image,
                      self.itemsById[tab.identifier]?["networkUrl"] as? String == networkUrl else { return }
                tab.image = image.withRenderingMode(.alwaysOriginal)
            }
            return
        }

        let image = Self.icon(symbol: item["sfSymbol"], asset: item["assetName"])
        // Like the existing tab bar: the Liquid Glass bar ignores unselectedItemTintColor.
        tab.image = unselectedColor.map { color in
            image.map { symbol in
                // Drawn to a bitmap: the bar recolours symbol images whatever their rendering mode.
                UIGraphicsImageRenderer(size: symbol.size).image { _ in
                    symbol.withTintColor(color, renderingMode: .alwaysOriginal).draw(at: .zero)
                }.withRenderingMode(.alwaysOriginal)
            }
        } ?? image
        Self.setSelectedImage(Self.icon(symbol: item["selectedSfSymbol"], asset: item["selectedAssetName"]), on: tab)
    }

    /// Set through KVC: `UITab.selectedImage` is missing from older SDKs, which
    /// the plugin must still build with.
    private static func setSelectedImage(_ image: UIImage?, on tab: UITab) {
        guard tab.responds(to: NSSelectorFromString("setSelectedImage:")) else { return }
        tab.setValue(image, forKey: "selectedImage")
    }

    /// An SF Symbol, else an image in the app's asset catalog, else a Flutter asset.
    private static func icon(symbol: Any?, asset: Any?) -> UIImage? {
        if let name = symbol as? String, !name.isEmpty {
            return (UIImage(systemName: name) ?? UIImage(named: name))?.withRenderingMode(.alwaysTemplate)
        }
        if let name = asset as? String, !name.isEmpty {
            return NativeRootTabImages.flutterAsset(name)?.withRenderingMode(.alwaysTemplate)
        }
        return nil
    }

    /// Setting `selectedTab` in code does not call the delegate, so this never echoes back to Dart.
    private func selectTab(at index: Int) {
        guard tabIds.indices.contains(index),
              let tab = self.tab(forIdentifier: tabIds[index]),
              selectedTab !== tab else { return }
        selectedTab = tab
    }

    private func updateTabBarHidden() {
        let isHidden = isHiddenByFlutter || tabIds.isEmpty
        guard isHidden != isTabBarHidden else { return }
        setTabBarHidden(isHidden, animated: true)
    }

    func tabBarController(_ tabBarController: UITabBarController, shouldSelectTab tab: UITab) -> Bool {
        // The action tab runs an action, like a button, and never becomes the open tab.
        guard tab.identifier == actionId else { return true }
        channel.invokeMethod("onAction", arguments: ["id": tab.identifier])
        return false
    }

    func tabBarController(_ tabBarController: UITabBarController, didSelectTab selectedTab: UITab, previousTab: UITab?) {
        guard let index = tabIds.firstIndex(of: selectedTab.identifier) else { return }
        channel.invokeMethod("onTabSelected", arguments: ["index": index])
    }
}

/// An empty tab page. The page on screen holds the one Flutter view, which
/// draws every tab itself.
@available(iOS 27.0, *)
private final class NativeRootTabSlot: UIViewController {
    private let flutterViewController: FlutterViewController

    init(flutterViewController: FlutterViewController) {
        self.flutterViewController = flutterViewController
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    // Flutter pauses and drops its surface when told it disappeared, which
    // would blank the screen on every tab switch.
    override var shouldAutomaticallyForwardAppearanceMethods: Bool { false }

    override var childForStatusBarStyle: UIViewController? { children.first }
    override var childForStatusBarHidden: UIViewController? { children.first }
    override var childForHomeIndicatorAutoHidden: UIViewController? { children.first }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
    }

    // Taken over once this page is in the window, so the Flutter view moves
    // between pages without leaving the window.
    override func viewIsAppearing(_ animated: Bool) {
        super.viewIsAppearing(animated)
        guard flutterViewController.parent !== self else { return }
        let isFirstPage = flutterViewController.parent == nil
        if !isFirstPage {
            flutterViewController.willMove(toParent: nil)
            flutterViewController.removeFromParent()
        }
        addChild(flutterViewController)
        flutterViewController.view.frame = view.bounds
        flutterViewController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(flutterViewController.view)
        flutterViewController.didMove(toParent: self)
        // The window told Flutter it disappeared when it stopped being the root.
        if isFirstPage {
            flutterViewController.beginAppearanceTransition(true, animated: false)
            flutterViewController.endAppearanceTransition()
        }
    }
}

/// Avatar and Flutter asset icons for the tabs, drawn the same way as the
/// existing tab bar platform view draws them.
private enum NativeRootTabImages {
    private static let cache = NSCache<NSString, UIImage>()
    private static let iconSize = CGSize(width: 26, height: 26)

    /// A Flutter asset image, shrunk to tab icon size.
    static func flutterAsset(_ name: String) -> UIImage? {
        guard let image = UIImage(named: FlutterDartProject.lookupKey(forAsset: name)) else { return nil }
        guard image.size.width > iconSize.width || image.size.height > iconSize.height else { return image }
        let ratio = min(iconSize.width / image.size.width, iconSize.height / image.size.height)
        let size = CGSize(width: image.size.width * ratio, height: image.size.height * ratio)
        return UIGraphicsImageRenderer(size: size).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }

    static func loadRuntimeImage(filePath: String, networkURL: String) -> UIImage? {
        if !filePath.isEmpty, let image = UIImage(contentsOfFile: filePath) {
            return avatarImage(from: image)
        }
        if !networkURL.isEmpty, let cached = cache.object(forKey: networkURL as NSString) {
            return avatarImage(from: cached)
        }
        return nil
    }

    static func fetchNetworkImageIfNeeded(urlString: String, completion: @escaping (UIImage?) -> Void) {
        guard let url = URL(string: urlString) else { return completion(nil) }
        URLSession.shared.dataTask(with: url) { data, _, _ in
            let image = data.flatMap(UIImage.init(data:))
            if let image = image {
                cache.setObject(image, forKey: urlString as NSString)
            }
            let avatar = image.map(avatarImage(from:))
            DispatchQueue.main.async { completion(avatar) }
        }.resume()
    }

    /// The image cropped to a circle, like a profile picture.
    private static func avatarImage(from image: UIImage) -> UIImage {
        UIGraphicsImageRenderer(size: iconSize).image { _ in
            UIBezierPath(ovalIn: CGRect(origin: .zero, size: iconSize)).addClip()
            let scale = max(iconSize.width / image.size.width, iconSize.height / image.size.height)
            let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
            let origin = CGPoint(x: (iconSize.width - size.width) / 2, y: (iconSize.height - size.height) / 2)
            image.draw(in: CGRect(origin: origin, size: size))
        }
    }
}
