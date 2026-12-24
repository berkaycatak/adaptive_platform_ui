import Flutter
import UIKit

/// Factory for creating iOS 26 native segmented control platform views
class iOS26SegmentedControlViewFactory: NSObject, FlutterPlatformViewFactory {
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
        return iOS26SegmentedControlView(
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

/// Native iOS 26 segmented control implementation
class iOS26SegmentedControlView: NSObject, FlutterPlatformView {
    private var _view: UIView
    private var segmentedControl: UISegmentedControl!
    private var channel: FlutterMethodChannel
    private var controlId: Int
    private var isDark: Bool = false
    private var tintColor: UIColor?
    private var textColor: UIColor?
    private var selectedTextColor: UIColor?

    init(
        frame: CGRect,
        viewIdentifier viewId: Int64,
        arguments args: Any?,
        binaryMessenger messenger: FlutterBinaryMessenger
    ) {
        _view = UIView(frame: frame)

        if let config = args as? [String: Any] {
            controlId = config["id"] as? Int ?? 0
            isDark = config["isDark"] as? Bool ?? false
        } else {
            controlId = 0
        }

        channel = FlutterMethodChannel(
            name: "adaptive_platform_ui/ios26_segmented_control_\(controlId)",
            binaryMessenger: messenger
        )

        super.init()

        createNativeSegmentedControl(with: args)

        channel.setMethodCallHandler { [weak self] (call, result) in
            self?.handleMethodCall(call, result: result)
        }
    }

    func view() -> UIView {
        return _view
    }

    private func createNativeSegmentedControl(with args: Any?) {
        segmentedControl = UISegmentedControl()
        segmentedControl.translatesAutoresizingMaskIntoConstraints = false
        segmentedControl.isUserInteractionEnabled = true
        _view.isUserInteractionEnabled = true

        if let config = args as? [String: Any] {
            configureSegments(config)

            // Set enabled state
            if let enabled = config["enabled"] as? Bool {
                segmentedControl.isEnabled = enabled
            }

            // Set tint color if provided
            if let tintColorValue = config["tintColor"] as? Int {
                tintColor = colorFromARGB(tintColorValue)
            }

            if let textColorValue = config["textColor"] as? Int {
                textColor = colorFromARGB(textColorValue)
            }
            if let selectedTextColorValue = config["selectedTextColor"] as? Int {
                selectedTextColor = colorFromARGB(selectedTextColorValue)
            }

            // Apply dark mode
            if let isDark = config["isDark"] as? Bool {
                if #available(iOS 13.0, *) {
                    _view.overrideUserInterfaceStyle = isDark ? .dark : .light
                }
            }
        }

        applyTheme()

        _view.addSubview(segmentedControl)
        NSLayoutConstraint.activate([
            segmentedControl.leadingAnchor.constraint(equalTo: _view.leadingAnchor),
            segmentedControl.trailingAnchor.constraint(equalTo: _view.trailingAnchor),
            segmentedControl.topAnchor.constraint(equalTo: _view.topAnchor),
            segmentedControl.bottomAnchor.constraint(equalTo: _view.bottomAnchor),
        ])

        segmentedControl.addTarget(self, action: #selector(segmentChanged), for: .valueChanged)
    }

    private func configureSegments(_ config: [String: Any]) {
        segmentedControl.removeAllSegments()
        let labels = config["labels"] as? [String] ?? []
        if let symbols = config["sfSymbols"] as? [String], !symbols.isEmpty {
            let size = config["iconSize"] as? NSNumber
            let color = (config["iconColor"] as? Int).map(colorFromARGB)
            for (index, symbol) in symbols.enumerated() {
                guard var image = UIImage(systemName: symbol) else {
                    // Keep callback indices aligned when a symbol is unavailable.
                    let title = labels.indices.contains(index) ? labels[index] : symbol
                    segmentedControl.insertSegment(withTitle: title, at: index, animated: false)
                    continue
                }
                if let size = size {
                    image = image.withConfiguration(UIImage.SymbolConfiguration(pointSize: CGFloat(size.doubleValue)))
                }
                if let color = color {
                    image = image.withTintColor(color, renderingMode: .alwaysOriginal)
                }
                segmentedControl.insertSegment(with: image, at: index, animated: false)
            }
        } else {
            for (index, label) in labels.enumerated() {
                segmentedControl.insertSegment(withTitle: label, at: index, animated: false)
            }
        }

        let index = config["selectedIndex"] as? Int ?? UISegmentedControl.noSegment
        segmentedControl.selectedSegmentIndex = (0..<segmentedControl.numberOfSegments).contains(index)
            ? index : UISegmentedControl.noSegment
    }

    private func colorFromARGB(_ argb: Int) -> UIColor {
        let a = CGFloat((argb >> 24) & 0xFF) / 255.0
        let r = CGFloat((argb >> 16) & 0xFF) / 255.0
        let g = CGFloat((argb >> 8) & 0xFF) / 255.0
        let b = CGFloat(argb & 0xFF) / 255.0
        return UIColor(red: r, green: g, blue: b, alpha: a)
    }

    private func applyTheme() {
        let normalTextColor = textColor ?? .label
        let selectedColor = selectedTextColor ?? normalTextColor
        let font = UIFont.systemFont(ofSize: 13, weight: .medium)
        let normalAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: normalTextColor,
            .font: font,
        ]
        let selectedAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: selectedColor,
            .font: font,
        ]
        let disabledAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: normalTextColor.withAlphaComponent(0.5),
            .font: font,
        ]

        if let tintColor = tintColor {
            segmentedControl.selectedSegmentTintColor = tintColor
        }
        segmentedControl.setTitleTextAttributes(normalAttributes, for: .normal)
        segmentedControl.setTitleTextAttributes(selectedAttributes, for: .selected)
        segmentedControl.setTitleTextAttributes(selectedAttributes, for: [.selected, .highlighted])
        segmentedControl.setTitleTextAttributes(selectedAttributes, for: [.selected, .focused])
        segmentedControl.setTitleTextAttributes(disabledAttributes, for: .disabled)
        segmentedControl.setNeedsLayout()
        segmentedControl.layoutIfNeeded()
    }

    @objc private func segmentChanged() {
        applyTheme()
        channel.invokeMethod("valueChanged", arguments: ["index": segmentedControl.selectedSegmentIndex])

        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
    }

    private func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "setEnabled":
            if let args = call.arguments as? [String: Any], let enabled = args["enabled"] as? Bool {
                segmentedControl.isEnabled = enabled
            }
            result(nil)

        case "setSegments":
            if let args = call.arguments as? [String: Any] {
                configureSegments(args)
                applyTheme()
            }
            result(nil)

        case "setSelectedIndex":
            if let args = call.arguments as? [String: Any],
               let index = args["index"] as? Int {
                if index >= 0 && index < segmentedControl.numberOfSegments {
                    segmentedControl.selectedSegmentIndex = index
                } else if index == -1 {
                    segmentedControl.selectedSegmentIndex = UISegmentedControl.noSegment
                }
            }
            result(nil)

        case "setBrightness":
            if let args = call.arguments as? [String: Any] {
                if let dark = args["isDark"] as? Bool {
                    isDark = dark
                    if #available(iOS 13.0, *) {
                        _view.overrideUserInterfaceStyle = dark ? .dark : .light
                    }
                }
                if let tintColorValue = args["tintColor"] as? Int {
                    tintColor = colorFromARGB(tintColorValue)
                }

                if let textColorValue = args["textColor"] as? Int {
                    textColor = colorFromARGB(textColorValue)
                }
                if let selectedTextColorValue = args["selectedTextColor"] as? Int {
                    selectedTextColor = colorFromARGB(selectedTextColorValue)
                }

                applyTheme()
            }
            result(nil)

        default:
            result(FlutterMethodNotImplemented)
        }
    }
}
