import UIKit
import ImageIO
import Flutter

// MARK: - Factory
class iOS26ToolbarFactory: NSObject, FlutterPlatformViewFactory {
    private var messenger: FlutterBinaryMessenger

    init(messenger: FlutterBinaryMessenger) {
        self.messenger = messenger
        super.init()
    }

    func create(
        withFrame frame: CGRect,
        viewIdentifier viewId: Int64,
        arguments args: Any?
    ) -> FlutterPlatformView {
        return iOS26ToolbarPlatformView(
            frame: frame,
            viewIdentifier: viewId,
            arguments: args,
            binaryMessenger: messenger
        )
    }

    func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
        return FlutterStandardMessageCodec.sharedInstance()
    }
}

// MARK: - Container View with Gradient
class ToolbarContainerView: UIView {
    var gradientLayer: CAGradientLayer?
    var onTraitChange: (() -> Void)?

    override func layoutSubviews() {
        super.layoutSubviews()
        // Extend gradient below the container bounds for smooth fade
        gradientLayer?.frame = CGRect(x: 0, y: 0, width: bounds.width, height: bounds.height + 30)
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if traitCollection.hasDifferentColorAppearance(comparedTo: previousTraitCollection) {
            onTraitChange?()
        }
    }
}

// MARK: - Platform View
class iOS26ToolbarPlatformView: NSObject, FlutterPlatformView {
    private var containerView: ToolbarContainerView
    private var navigationBar: UINavigationBar
    private var navigationItem: UINavigationItem
    private var channel: FlutterMethodChannel

    private var isDark: Bool = false
    private var perActionTintTags: Set<Int> = []

    init(
        frame: CGRect,
        viewIdentifier viewId: Int64,
        arguments args: Any?,
        binaryMessenger messenger: FlutterBinaryMessenger
    ) {
        containerView = ToolbarContainerView(frame: frame)
        navigationBar = UINavigationBar()
        navigationItem = UINavigationItem()
        channel = FlutterMethodChannel(
            name: "adaptive_platform_ui/ios26_toolbar_\(viewId)",
            binaryMessenger: messenger
        )

        if let params = args as? [String: Any] {
            isDark = params["isDark"] as? Bool ?? false
        }

        super.init()

        // Apply Flutter's brightness override
        if #available(iOS 13.0, *) {
            containerView.overrideUserInterfaceStyle = isDark ? .dark : .light
        }

        // The fixed toolbar host stacks one bar per page and fades them, so it
        // draws a single gradient of its own behind them instead.
        let showsGradient = (args as? [String: Any])?["showsGradient"] as? Bool ?? true
        if showsGradient {
            setupGradient()
        }
        setupNavigationBar()

        if let params = args as? [String: Any] {
            applyDirection(isRtl: params["isRtl"] as? Bool ?? false)
            configureItems(params)
            // Apply global tint color after configuring items
            if let n = params["tint"] as? NSNumber {
                let color = Self.colorFromARGB(n.intValue)
                containerView.tintColor = color
                navigationBar.tintColor = color
                // Apply to items that don't have their own per-action tint
                for item in (navigationItem.leftBarButtonItems ?? []) + (navigationItem.rightBarButtonItems ?? []) {
                    if !perActionTintTags.contains(item.tag) {
                        item.tintColor = color
                    }
                }
            }
        }

        channel.setMethodCallHandler { [weak self] call, result in
            self?.handleMethodCall(call, result: result)
        }
    }

    func view() -> UIView {
        return containerView
    }

    private func setupGradient() {
        containerView.clipsToBounds = false

        // Add gradient layer for better text readability
        let gradientLayer = CAGradientLayer()
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0.0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1.0)
        containerView.layer.insertSublayer(gradientLayer, at: 0)
        containerView.gradientLayer = gradientLayer
        containerView.onTraitChange = { [weak self] in
            self?.updateGradientColors()
        }
        updateGradientColors()
    }

    private func setupNavigationBar() {
        containerView.backgroundColor = .clear
        // Keeps glass buttons from turning blue after a menu closes
        containerView.tintColor = .label

        // Make navigation bar transparent to show gradient behind
        navigationBar.translatesAutoresizingMaskIntoConstraints = false
        navigationBar.items = [navigationItem]

        // Configure transparent appearance
        if #available(iOS 13.0, *) {
            let appearance = UINavigationBarAppearance()
            appearance.configureWithTransparentBackground()
            appearance.backgroundColor = .clear
            appearance.shadowColor = .clear
            navigationBar.standardAppearance = appearance
            navigationBar.scrollEdgeAppearance = appearance
            if #available(iOS 15.0, *) {
                navigationBar.compactAppearance = appearance
            }
        }

        containerView.addSubview(navigationBar)

        // The bar sits where the system puts top bars: below the status bar on
        // iPhones, in the status island's row on the open iPhone Duo.
        let topAnchor =
            BarLayoutRegion.layoutGuide(in: containerView, edge: .top, extent: 44)?.topAnchor
            ?? containerView.safeAreaLayoutGuide.topAnchor
        NSLayoutConstraint.activate([
            navigationBar.topAnchor.constraint(equalTo: topAnchor),
            navigationBar.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            navigationBar.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            navigationBar.bottomAnchor.constraint(equalTo: containerView.bottomAnchor)
        ])
    }

    private func updateGradientColors() {
        let isDarkMode = containerView.traitCollection.userInterfaceStyle == .dark
        let baseColor = isDarkMode ? UIColor.black : UIColor.white

        // Subtle gradient for text readability
        containerView.gradientLayer?.colors = [
            baseColor.withAlphaComponent(0.85).cgColor,  // 0% - slightly transparent top
            baseColor.withAlphaComponent(0.6).cgColor,   // 40% - fade
            baseColor.withAlphaComponent(0.2).cgColor,   // 70% - more fade
            baseColor.withAlphaComponent(0.0).cgColor    // 100% - transparent
        ]
        containerView.gradientLayer?.locations = [0.0, 0.4, 0.7, 1.0]
    }

    private func configureItems(_ params: [String: Any]) {
        // Title
        if let title = params["title"] as? String {
            navigationItem.title = title
        }

        // Leading/Back button
        var leadingItems: [UIBarButtonItem] = []

        // UIKit lays out the title between its bar items. Account for Back,
        // which Flutter draws above this bar during navigation transitions.
        if let width = params["backButtonWidth"] as? CGFloat, width > 0 {
            let space = UIView(frame: CGRect(x: 0, y: 0, width: width, height: 1))
            space.isUserInteractionEnabled = false
            let item = UIBarButtonItem(customView: space)
            item.isAccessibilityElement = false
            if #available(iOS 26.0, *) { item.hidesSharedBackground = true }
            leadingItems.append(item)
        }

        if let leading = params["leading"] as? String {
            let leadingButton: UIBarButtonItem
            if leading.isEmpty {
                leadingButton = UIBarButtonItem(
                    image: UIImage(systemName: "chevron.left"),
                    style: .plain,
                    target: self,
                    action: #selector(leadingTapped)
                )
            } else {
                leadingButton = UIBarButtonItem(
                    title: leading,
                    style: .plain,
                    target: self,
                    action: #selector(leadingTapped)
                )
            }
            leadingItems.append(leadingButton)
        }

        // Process actions
        var leftGroup: [UIBarButtonItem] = []
        var rightGroup: [UIBarButtonItem] = []
        // Zero until the view is in a window: the bar is built before that
        let displayScale = containerView.traitCollection.displayScale > 0
            ? containerView.traitCollection.displayScale
            : 3

        if let actions = params["actions"] as? [[String: Any]] {
            // First pass: check if any flexible spacer exists
            let hasFlexible = actions.contains { ($0["spacerAfter"] as? Int) == 2 }

            // Second pass: build buttons
            var foundFlexible = false

            for (index, action) in actions.enumerated() {
                var button: UIBarButtonItem?

                if let menuEntries = action["menu"] as? [[String: Any]] {
                    let menu = makeMenu(menuEntries, actionIndex: index)
                    if let image = Self.itemImage(for: action, scale: displayScale) {
                        button = UIBarButtonItem(image: image, menu: menu)
                    } else {
                        button = UIBarButtonItem(
                            title: action["title"] as? String,
                            menu: menu
                        )
                    }
                } else if let image = Self.itemImage(for: action, scale: displayScale) {
                    button = UIBarButtonItem(
                        image: image,
                        style: .plain,
                        target: self,
                        action: #selector(actionTapped(_:))
                    )
                } else if let title = action["title"] as? String {
                    button = UIBarButtonItem(
                        title: title,
                        style: .plain,
                        target: self,
                        action: #selector(actionTapped(_:))
                    )
                }

                if let btn = button {
                    btn.tag = index
                    if let label = action["label"] as? String {
                        btn.accessibilityLabel = label
                    }

                    // Badge (iOS 26+): UIKit draws the count.
                    // The bar is built from the platform channel, on the main
                    // thread; the badge API is main-actor isolated.
                    if let count = action["badge"] as? Int, count > 0 {
                        if #available(iOS 26.0, *) {
                            MainActor.assumeIsolated {
                                btn.badge = .count(count)
                            }
                        }
                    }

                    // Apply prominent style (iOS 26+)
                    if action["prominent"] as? Bool == true {
                        if #available(iOS 26.0, *) {
                            btn.style = .prominent
                        }
                    }

                    // Apply per-action tint color
                    if let n = action["tint"] as? NSNumber {
                        btn.tintColor = Self.colorFromARGB(n.intValue)
                        perActionTintTags.insert(index)
                    }

                    // If no flexible spacer exists, all go to right
                    // If flexible exists, split by it
                    if !hasFlexible {
                        rightGroup.append(btn)
                    } else if !foundFlexible {
                        leftGroup.append(btn)
                    } else {
                        rightGroup.append(btn)
                    }

                    // Check for spacers
                    if let spacerAfter = action["spacerAfter"] as? Int {
                        if spacerAfter == 1 {
                            // Fixed space
                            if #available(iOS 16.0, *) {
                                if !hasFlexible {
                                    rightGroup.append(.fixedSpace(12))
                                } else if !foundFlexible {
                                    leftGroup.append(.fixedSpace(12))
                                } else {
                                    rightGroup.append(.fixedSpace(12))
                                }
                            }
                        } else if spacerAfter == 2 {
                            // Flexible spacer - mark split point
                            foundFlexible = true
                        }
                    }
                }
            }
        }

        // Assign to navigation item
        navigationItem.leftBarButtonItems = leadingItems + leftGroup
        navigationItem.rightBarButtonItems = rightGroup.reversed()
    }

    /// Builds the menu of a bar button; dividers split it into inline groups
    private func makeMenu(_ entries: [[String: Any]], actionIndex: Int) -> UIMenu {
        var groups: [[UIMenuElement]] = []
        var current: [UIMenuElement] = []

        for (itemIndex, entry) in entries.enumerated() {
            if entry["divider"] as? Bool == true {
                if !current.isEmpty { groups.append(current); current = [] }
                continue
            }

            let title = entry["title"] as? String ?? ""
            let image = (entry["icon"] as? String).flatMap {
                UIImage(systemName: $0) ?? UIImage(named: $0)
            }
            var attributes: UIMenuElement.Attributes = []
            if entry["enabled"] as? Bool == false { attributes.insert(.disabled) }
            if entry["destructive"] as? Bool == true { attributes.insert(.destructive) }

            let subtitle = entry["subtitle"] as? String
            let action = UIAction(
                title: title,
                subtitle: subtitle?.isEmpty == false ? subtitle : nil,
                image: image,
                attributes: attributes
            ) { [weak self] _ in
                self?.channel.invokeMethod(
                    "onMenuItemTapped",
                    arguments: ["action": actionIndex, "item": itemIndex]
                )
            }
            current.append(action)
        }
        if !current.isEmpty { groups.append(current) }

        return UIMenu(
            title: "",
            children: groups.map { UIMenu(title: "", options: .displayInline, children: $0) }
        )
    }

    @objc private func leadingTapped() {
        channel.invokeMethod("onLeadingTapped", arguments: nil)
    }

    @objc private func actionTapped(_ sender: UIBarButtonItem) {
        channel.invokeMethod("onActionTapped", arguments: ["index": sender.tag])
    }

    /// Mirrors the bar for a right-to-left app: the back button and leading
    /// items move to the right, trailing items to the left, as UIKit does for
    /// an Arabic or Hebrew app. The app's `Directionality` wins over the
    /// device locale, as it does for the native tab bar.
    private func applyDirection(isRtl: Bool) {
        let attribute: UISemanticContentAttribute = isRtl ? .forceRightToLeft : .forceLeftToRight
        navigationBar.semanticContentAttribute = attribute
        containerView.semanticContentAttribute = attribute
        if #available(iOS 17.0, *) {
            navigationBar.traitOverrides.layoutDirection = isRtl ? .rightToLeft : .leftToRight
            containerView.traitOverrides.layoutDirection = isRtl ? .rightToLeft : .leftToRight
        }
    }

    private func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "setDirectionality":
            guard let args = call.arguments as? [String: Any],
                  let isRtl = (args["isRtl"] as? NSNumber)?.boolValue else {
                result(FlutterError(code: "bad_args", message: "Missing isRtl", details: nil))
                return
            }
            applyDirection(isRtl: isRtl)
            result(nil)
        case "updateTitle":
            if let args = call.arguments as? [String: Any], let title = args["title"] as? String {
                navigationItem.title = title
                result(nil)
            } else {
                result(FlutterMethodNotImplemented)
            }
        case "setBrightness":
            if let args = call.arguments as? [String: Any],
               let dark = args["isDark"] as? Bool {
                isDark = dark
                if #available(iOS 13.0, *) {
                    containerView.overrideUserInterfaceStyle = dark ? .dark : .light
                }
            }
            result(nil)
        case "updateActions":
            if let args = call.arguments as? [String: Any] {
                perActionTintTags.removeAll()
                configureItems(args)
                // Re-apply global tint to items without per-action tint
                if let globalTint = navigationBar.tintColor {
                    for item in (navigationItem.leftBarButtonItems ?? []) + (navigationItem.rightBarButtonItems ?? []) {
                        if !perActionTintTags.contains(item.tag) {
                            item.tintColor = globalTint
                        }
                    }
                }
            }
            result(nil)
        case "setStyle":
            if let args = call.arguments as? [String: Any] {
                if let tintValue = args["tint"] {
                    if let n = tintValue as? NSNumber {
                        let color = Self.colorFromARGB(n.intValue)
                        containerView.tintColor = color
                        navigationBar.tintColor = color
                        for item in (navigationItem.leftBarButtonItems ?? []) + (navigationItem.rightBarButtonItems ?? []) {
                            if !perActionTintTags.contains(item.tag) {
                                item.tintColor = color
                            }
                        }
                    } else if tintValue is NSNull {
                        containerView.tintColor = .label
                        navigationBar.tintColor = nil
                        for item in (navigationItem.leftBarButtonItems ?? []) + (navigationItem.rightBarButtonItems ?? []) {
                            if !perActionTintTags.contains(item.tag) {
                                item.tintColor = nil
                            }
                        }
                    }
                }
            }
            result(nil)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    /// Side, in points, of a picture shown as a bar item (a profile photo): the
    /// size of the glyph of the other items, with room to read as a face.
    private static let pictureSize: CGFloat = 30

    /// What an action shows: its picture when it sends one that decodes, its
    /// SF Symbol (or an image of the app's assets) otherwise.
    private static func itemImage(for action: [String: Any], scale: CGFloat) -> UIImage? {
        if let data = (action["image"] as? FlutterStandardTypedData)?.data,
           let picture = roundPicture(from: data, scale: scale) {
            return picture
        }
        guard let icon = action["icon"] as? String else { return nil }
        return UIImage(systemName: icon) ?? UIImage(named: icon)
    }

    /// [data] as a circle of [pictureSize], rendered as it is: the bar does
    /// not tint it. Decoded at the size it is drawn (an ImageIO thumbnail),
    /// not at the size of the file.
    private static func roundPicture(from data: Data, scale: CGFloat) -> UIImage? {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: pictureSize * scale,
        ]
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let thumbnail = CGImageSourceCreateThumbnailAtIndex(
                source, 0, options as CFDictionary
              ) else { return nil }

        let size = CGSize(width: pictureSize, height: pictureSize)
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        let rendered = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            UIBezierPath(ovalIn: CGRect(origin: .zero, size: size)).addClip()
            // Fill the circle, centered, whatever the picture's proportions.
            let picture = UIImage(cgImage: thumbnail, scale: scale, orientation: .up)
            let ratio = max(size.width / picture.size.width, size.height / picture.size.height)
            let drawn = CGSize(width: picture.size.width * ratio, height: picture.size.height * ratio)
            picture.draw(in: CGRect(
                x: (size.width - drawn.width) / 2,
                y: (size.height - drawn.height) / 2,
                width: drawn.width,
                height: drawn.height
            ))
        }
        return rendered.withRenderingMode(.alwaysOriginal)
    }

    private static func colorFromARGB(_ argb: Int) -> UIColor {
        let a = CGFloat((argb >> 24) & 0xFF) / 255.0
        let r = CGFloat((argb >> 16) & 0xFF) / 255.0
        let g = CGFloat((argb >> 8) & 0xFF) / 255.0
        let b = CGFloat(argb & 0xFF) / 255.0
        return UIColor(red: r, green: g, blue: b, alpha: a)
    }
}
