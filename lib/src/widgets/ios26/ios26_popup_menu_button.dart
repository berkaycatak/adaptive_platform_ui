import 'dart:io';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';

/// Placeholder width used for a text/standard popup button when it is laid out
/// in an unbounded-width context before its native intrinsic width has been
/// measured. It resizes to the real width once UIKit reports it.
const double _kUnboundedFallbackWidth = 120.0;

/// Base type for entries in a popup menu
abstract class AdaptivePopupMenuEntry {
  /// Const constructor for subclasses
  const AdaptivePopupMenuEntry();
}

/// A selectable item in a popup menu
class AdaptivePopupMenuItem<T> extends AdaptivePopupMenuEntry {
  /// Creates a selectable popup menu item
  const AdaptivePopupMenuItem({
    required this.label,
    this.subtitle,
    this.icon,
    this.imageBytes,
    this.enabled = true,
    this.isDestructive = false,
    this.selected = false,
    this.value,
  });

  /// Display label for the item
  final String label;

  /// Optional subtitle displayed below the label
  final String? subtitle;

  /// Optional icon (SF Symbol String for iOS 26+, IconData for iOS <26 and Android)
  final dynamic icon;

  /// Optional image bytes (e.g. an avatar) displayed as the item's image,
  /// clipped to a circle. Takes precedence over [icon] when both are set.
  final Uint8List? imageBytes;

  /// Whether the item can be selected
  final bool enabled;

  /// If true, renders the item in red (destructive action styling)
  final bool isDestructive;

  /// If true, marks the item as the currently selected one.
  ///
  /// On iOS 14+ native menus this sets `UIAction.state = .on`, showing the
  /// system's trailing checkmark. On Material popup menus and the iOS <26
  /// action-sheet fallback a leading checkmark is shown instead.
  final bool selected;

  /// Optional value of type T associated with this item
  final T? value;
}

/// A visual divider between popup menu items
class AdaptivePopupMenuDivider extends AdaptivePopupMenuEntry {
  /// Creates a visual divider between items
  ///
  /// [title] names the group that follows it. On iOS 26+ it becomes the title
  /// of the inline UIMenu section, which is where the platform puts such a
  /// label. A divider placed before the first item titles that first group
  /// without drawing a separator.
  const AdaptivePopupMenuDivider({this.title});

  /// Optional title for the group that follows this divider
  final String? title;
}

/// Button style for popup menu button
enum PopupButtonStyle {
  plain,
  gray,
  tinted,
  bordered,
  borderedProminent,
  filled,
  glass,
  prominentGlass,
}

/// Native iOS 26 popup menu button implementation using platform views
class IOS26PopupMenuButton<T> extends StatefulWidget {
  /// Creates a text-labeled popup menu button
  const IOS26PopupMenuButton({
    super.key,
    required this.buttonLabel,
    required this.items,
    required this.onSelected,
    this.tint,
    this.height = 32.0,
    this.shrinkWrap = false,
    this.buttonStyle = PopupButtonStyle.plain,
    this.onOpened,
    this.onClosed,
  }) : buttonIcon = null,
       iconSize = null,
       child = null,
       width = null,
       round = false,
       triggerOnLongPress = false,
       onTap = null;

  /// Creates a round, icon-only popup menu button
  const IOS26PopupMenuButton.icon({
    super.key,
    required this.buttonIcon,
    required this.items,
    required this.onSelected,
    this.tint,
    double size = 44.0,
    this.iconSize,
    this.buttonStyle = PopupButtonStyle.glass,
    this.onOpened,
    this.onClosed,
  }) : buttonLabel = null,
       child = null,
       round = true,
       width = size,
       height = size,
       shrinkWrap = false,
       triggerOnLongPress = false,
       onTap = null;

  /// Creates a popup menu button with a custom child widget
  const IOS26PopupMenuButton.widget({
    super.key,
    required this.items,
    required this.onSelected,
    this.tint,
    this.buttonStyle = PopupButtonStyle.plain,
    this.triggerOnLongPress = false,
    this.onTap,
    this.onOpened,
    this.onClosed,
    required this.child,
  }) : buttonLabel = null,
       buttonIcon = null,
       iconSize = null,
       round = false,
       width = null,
       height = 32.0,
       shrinkWrap = true,
       assert(
         onTap == null || triggerOnLongPress,
         'onTap is only used with triggerOnLongPress: true (tap fires onTap, '
         'long-press opens the menu).',
       );

  /// Text for the button (null when using icon)
  final String? buttonLabel;

  /// Icon for the button (non-null in icon mode)
  final String? buttonIcon;

  /// Point size of the SF Symbol in [buttonIcon]; null keeps UIKit's default.
  final double? iconSize;

  /// Custom child widget (non-null in widget mode)
  final Widget? child;

  /// When true, menu shows on long press instead of tap (iOS 14+).
  final bool triggerOnLongPress;

  /// Optional tap callback for widget mode. Pairs with [triggerOnLongPress]:
  /// when `triggerOnLongPress` is true, a regular tap fires this callback while
  /// a long-press opens the menu. Has no effect unless `triggerOnLongPress` is
  /// true (asserted in the constructor).
  final VoidCallback? onTap;

  /// Fixed width in icon mode
  final double? width;

  /// Whether this is the round icon variant
  final bool round;

  /// Entries that populate the popup menu
  final List<AdaptivePopupMenuEntry> items;

  /// Called with the selected index when the user makes a selection
  final void Function(int index, AdaptivePopupMenuItem<T> entry) onSelected;

  /// Called when the menu appears.
  final VoidCallback? onOpened;

  /// Called when the menu goes away, whether an entry was picked or not;
  /// after [onSelected].
  final VoidCallback? onClosed;

  /// Tint color for the control
  final Color? tint;

  /// Control height; icon mode uses diameter semantics
  final double height;

  /// If true, sizes the control to its intrinsic width
  final bool shrinkWrap;

  /// Visual style to apply to the button
  final PopupButtonStyle buttonStyle;

  /// Whether this instance is configured as an icon button variant
  bool get isIconButton => buttonIcon != null;

  @override
  State<IOS26PopupMenuButton<T>> createState() =>
      _IOS26PopupMenuButtonState<T>();
}

class _IOS26PopupMenuButtonState<T> extends State<IOS26PopupMenuButton<T>> {
  MethodChannel? _channel;
  bool? _lastIsDark;
  int? _lastTint;
  double? _intrinsicWidth;

  bool get _isDark =>
      MediaQuery.platformBrightnessOf(context) == Brightness.dark;
  Color? get _effectiveTint =>
      widget.tint ?? CupertinoTheme.of(context).primaryColor;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncBrightnessIfNeeded();
  }

  @override
  void didUpdateWidget(IOS26PopupMenuButton<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Sync any changes to brightness or tint
    _syncBrightnessIfNeeded();

    // Check if menu items have changed
    if (_hasMenuItemsChanged(oldWidget.items, widget.items)) {
      _updateMenuItems();
    }

    // Check if button label or icon has changed
    if (oldWidget.buttonLabel != widget.buttonLabel ||
        oldWidget.buttonIcon != widget.buttonIcon) {
      _updateButtonContent();
    }
  }

  Future<void> _updateButtonContent() async {
    final ch = _channel;
    if (ch == null) return;

    try {
      await ch.invokeMethod('updateButtonContent', {
        if (widget.buttonLabel != null) 'buttonTitle': widget.buttonLabel,
        if (widget.buttonIcon != null) 'buttonIconName': widget.buttonIcon,
        if (widget.iconSize != null) 'buttonIconSize': widget.iconSize,
      });
    } catch (_) {}
  }

  bool _hasMenuItemsChanged(
    List<AdaptivePopupMenuEntry> oldItems,
    List<AdaptivePopupMenuEntry> newItems,
  ) {
    if (oldItems.length != newItems.length) return true;

    for (int i = 0; i < oldItems.length; i++) {
      final oldItem = oldItems[i];
      final newItem = newItems[i];

      if (oldItem.runtimeType != newItem.runtimeType) return true;

      if (oldItem is AdaptivePopupMenuItem<T> &&
          newItem is AdaptivePopupMenuItem<T>) {
        if (oldItem.label != newItem.label ||
            oldItem.subtitle != newItem.subtitle ||
            oldItem.icon != newItem.icon ||
            oldItem.imageBytes != newItem.imageBytes ||
            oldItem.enabled != newItem.enabled ||
            oldItem.isDestructive != newItem.isDestructive ||
            oldItem.selected != newItem.selected ||
            oldItem.value != newItem.value) {
          return true;
        }
      }
    }
    return false;
  }

  Future<void> _updateMenuItems() async {
    final ch = _channel;
    if (ch == null) return;

    // Flatten entries into parallel arrays for the platform view
    final labels = <String>[];
    final subtitles = <String>[];
    final symbols = <String>[];
    final imageData = <Uint8List?>[];
    final isDivider = <bool>[];
    final enabled = <bool>[];
    final isDestructive = <bool>[];
    final isSelected = <bool>[];

    for (final e in widget.items) {
      if (e is AdaptivePopupMenuDivider) {
        labels.add(e.title ?? '');
        subtitles.add('');
        symbols.add('');
        imageData.add(null);
        isDivider.add(true);
        enabled.add(false);
        isDestructive.add(false);
        isSelected.add(false);
      } else if (e is AdaptivePopupMenuItem<T>) {
        labels.add(e.label);
        subtitles.add(e.subtitle ?? '');
        symbols.add(e.icon is String ? e.icon as String : '');
        imageData.add(e.imageBytes);
        isDivider.add(false);
        enabled.add(e.enabled);
        isDestructive.add(e.isDestructive);
        isSelected.add(e.selected);
      }
    }

    try {
      await ch.invokeMethod('updateMenuItems', {
        'labels': labels,
        'subtitles': subtitles,
        'sfSymbols': symbols,
        'imageData': imageData,
        'isDivider': isDivider,
        'enabled': enabled,
        'isDestructive': isDestructive,
        'isSelected': isSelected,
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  int _colorToARGB(Color color) {
    return ((color.a * 255.0).round() & 0xff) << 24 |
        ((color.r * 255.0).round() & 0xff) << 16 |
        ((color.g * 255.0).round() & 0xff) << 8 |
        ((color.b * 255.0).round() & 0xff);
  }

  /// Whether this instance uses a custom child widget
  bool get isCustomWidget => widget.child != null;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb && Platform.isIOS) {
      // Flatten entries into parallel arrays for the platform view
      final labels = <String>[];
      final subtitles = <String>[];
      final symbols = <String>[];
      final imageData = <Uint8List?>[];
      final isDivider = <bool>[];
      final enabled = <bool>[];
      final isDestructiveList = <bool>[];
      final isSelectedList = <bool>[];

      for (final e in widget.items) {
        if (e is AdaptivePopupMenuDivider) {
          labels.add(e.title ?? '');
          subtitles.add('');
          symbols.add('');
          imageData.add(null);
          isDivider.add(true);
          enabled.add(false);
          isDestructiveList.add(false);
          isSelectedList.add(false);
        } else if (e is AdaptivePopupMenuItem<T>) {
          labels.add(e.label);
          subtitles.add(e.subtitle ?? '');
          symbols.add(e.icon is String ? e.icon as String : '');
          imageData.add(e.imageBytes);
          isDivider.add(false);
          enabled.add(e.enabled);
          isDestructiveList.add(e.isDestructive);
          isSelectedList.add(e.selected);
        }
      }

      final creationParams = <String, dynamic>{
        if (widget.buttonLabel != null) 'buttonTitle': widget.buttonLabel,
        if (widget.buttonIcon != null) 'buttonIconName': widget.buttonIcon,
        if (widget.iconSize != null) 'buttonIconSize': widget.iconSize,
        if (widget.isIconButton) 'round': true,
        if (isCustomWidget) 'customWidget': true, // Hide native button content
        if (widget.triggerOnLongPress) 'triggerOnLongPress': true,
        'buttonStyle': widget.buttonStyle.name,
        'labels': labels,
        'subtitles': subtitles,
        'sfSymbols': symbols,
        'imageData': imageData,
        'isDivider': isDivider,
        'enabled': enabled,
        'isDestructive': isDestructiveList,
        'isSelected': isSelectedList,
        'isDark': _isDark,
        if (_effectiveTint != null) 'tint': _colorToARGB(_effectiveTint!),
      };

      // Create a unique key based on button label/icon and items to force recreation on change
      final itemsKey = widget.items
          .map((item) {
            if (item is AdaptivePopupMenuItem<T>) {
              return '${item.label}_${item.subtitle}_${item.icon}_${item.enabled}_${item.selected}_${item.value}_${item.imageBytes?.length}';
            }
            return 'divider';
          })
          .join('_');

      final viewKey = ValueKey(
        '${widget.buttonLabel}_${widget.buttonIcon}_${widget.child?.runtimeType}_$itemsKey',
      );

      final platformView = UiKitView(
        key: viewKey,
        viewType: 'adaptive_platform_ui/ios26_popup_menu_button',
        creationParams: creationParams,
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: _onCreated,
        gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
          widget.triggerOnLongPress
              ? Factory<LongPressGestureRecognizer>(
                  () => LongPressGestureRecognizer(),
                )
              : Factory<TapGestureRecognizer>(() => TapGestureRecognizer()),
        },
      );

      // Custom widget mode: Stack with custom widget determining size
      if (isCustomWidget) {
        return Stack(
          fit: StackFit.passthrough,
          children: [
            widget.child!, // Determines size and is visible
            Positioned.fill(
              child: platformView, // Native button overlay catches long-press
            ),
            if (widget.triggerOnLongPress && widget.onTap != null)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: widget.onTap,
                ),
              ),
          ],
        );
      }

      // Standard mode: Use LayoutBuilder for sizing
      return LayoutBuilder(
        builder: (context, constraints) {
          final hasBoundedWidth = constraints.hasBoundedWidth;
          final preferIntrinsic = widget.shrinkWrap || !hasBoundedWidth;

          double? width;
          if (widget.isIconButton) {
            width = widget.width ?? widget.height;
          } else if (preferIntrinsic) {
            width = _intrinsicWidth;
          }

          // In an unbounded-width context (e.g. placed directly inside a Row)
          // the native platform view would try to expand to infinity before
          // its intrinsic width has been reported back from UIKit, throwing an
          // unbounded-constraints error on the first frame. Fall back to a
          // finite placeholder width until the real width arrives; it resizes
          // via setState once measured.
          if (!hasBoundedWidth && widget.width == null && width == null) {
            width = _kUnboundedFallbackWidth;
          }

          return SizedBox(
            height: widget.height,
            width:
                widget.width ??
                (preferIntrinsic
                    ? width
                    : (hasBoundedWidth ? constraints.maxWidth : null)),
            child: platformView,
          );
        },
      );
    }

    // Fallback to CupertinoButton with action sheet
    if (isCustomWidget) {
      return GestureDetector(
        onTap: () => _showContextMenu(context, Offset.zero),
        child: widget.child!,
      );
    }

    return SizedBox(
      height: widget.height,
      width: widget.isIconButton && widget.round
          ? (widget.width ?? widget.height)
          : null,
      child: CupertinoButton(
        padding: widget.isIconButton
            ? const EdgeInsets.all(4)
            : const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        onPressed: () => _showContextMenu(context, Offset.zero),
        child: widget.isIconButton
            ? const Icon(CupertinoIcons.ellipsis)
            : Text(widget.buttonLabel ?? ''),
      ),
    );
  }

  void _onCreated(int id) {
    final ch = MethodChannel(
      'adaptive_platform_ui/ios26_popup_menu_button_$id',
    );
    _channel = ch;
    ch.setMethodCallHandler(_onMethodCall);
    _lastTint = _effectiveTint != null ? _colorToARGB(_effectiveTint!) : null;
    _lastIsDark = _isDark;
    if (!widget.isIconButton) {
      _requestIntrinsicSize();
    }
  }

  Future<dynamic> _onMethodCall(MethodCall call) async {
    if (call.method == 'menuOpened') {
      widget.onOpened?.call();
    } else if (call.method == 'menuClosed') {
      widget.onClosed?.call();
    } else if (call.method == 'itemSelected') {
      final args = call.arguments as Map?;
      final idx = (args?['index'] as num?)?.toInt();

      if (idx != null) {
        // Native side skips dividers and only indexes selectable items
        final selectableItems = <AdaptivePopupMenuEntry>[];
        final originalIndices = <int>[];

        for (int i = 0; i < widget.items.length; i++) {
          if (widget.items[i] is AdaptivePopupMenuItem<T>) {
            selectableItems.add(widget.items[i]);
            originalIndices.add(i);
          }
        }

        if (idx >= 0 && idx < selectableItems.length) {
          final originalIndex = originalIndices[idx];
          final selectedEntry = widget.items[originalIndex];
          if (selectedEntry is AdaptivePopupMenuItem<T>) {
            widget.onSelected(originalIndex, selectedEntry);
          }
        }
      }
    }
    return null;
  }

  Future<void> _requestIntrinsicSize() async {
    final ch = _channel;
    if (ch == null) return;
    try {
      final size = await ch.invokeMethod<Map>('getIntrinsicSize');
      final w = (size?['width'] as num?)?.toDouble();
      if (w != null && mounted) {
        setState(() => _intrinsicWidth = w);
      }
    } catch (_) {}
  }

  Future<void> _syncBrightnessIfNeeded() async {
    final ch = _channel;
    if (ch == null) return;

    final isDark = _isDark;
    final tint = _effectiveTint != null ? _colorToARGB(_effectiveTint!) : null;

    if (_lastIsDark != isDark) {
      try {
        await ch.invokeMethod('setBrightness', {'isDark': isDark});
        _lastIsDark = isDark;
      } catch (_) {}
    }

    if (_lastTint != tint && tint != null) {
      try {
        await ch.invokeMethod('setStyle', {'tint': tint});
        _lastTint = tint;
      } catch (_) {}
    }
  }

  Widget _buildActionSheetItemContent(AdaptivePopupMenuItem<T> item) {
    final hasImage = item.imageBytes != null;
    final hasSubtitle = item.subtitle != null && item.subtitle!.isNotEmpty;

    if (!hasImage && !hasSubtitle) {
      if (!item.selected) return Text(item.label);
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(CupertinoIcons.checkmark, size: 18),
          const SizedBox(width: 8),
          Text(item.label),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (item.selected) ...[
          const Icon(CupertinoIcons.checkmark, size: 18),
          const SizedBox(width: 8),
        ],
        if (hasImage) ...[
          ClipOval(
            child: Image.memory(
              item.imageBytes!,
              width: 32,
              height: 32,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 10),
        ],
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: hasImage
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: [
            Text(item.label),
            if (hasSubtitle)
              Text(
                item.subtitle!,
                style: const TextStyle(
                  fontSize: 13,
                  color: CupertinoColors.secondaryLabel,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _showContextMenu(
    BuildContext context,
    Offset globalPosition,
  ) async {
    widget.onOpened?.call();
    final selected = await showCupertinoModalPopup<int>(
      context: context,
      builder: (ctx) {
        return CupertinoActionSheet(
          actions: [
            for (var i = 0; i < widget.items.length; i++)
              if (widget.items[i] is AdaptivePopupMenuItem<T>)
                CupertinoActionSheetAction(
                  onPressed: () => Navigator.of(ctx).pop(i),
                  isDestructiveAction:
                      (widget.items[i] as AdaptivePopupMenuItem<T>)
                          .isDestructive,
                  child: _buildActionSheetItemContent(
                    widget.items[i] as AdaptivePopupMenuItem<T>,
                  ),
                )
              else
                const SizedBox(height: 8),
          ],
          cancelButton: CupertinoActionSheetAction(
            onPressed: () => Navigator.of(ctx).pop(),
            isDefaultAction: true,
            child: Text(CupertinoLocalizations.of(ctx).cancelButtonLabel),
          ),
        );
      },
    );

    // Closed whatever the pick does, as in AdaptivePopupMenuButton.
    try {
      if (selected != null) {
        final selectedEntry = widget.items[selected];
        if (selectedEntry is AdaptivePopupMenuItem<T>) {
          widget.onSelected(selected, selectedEntry);
        }
      }
    } finally {
      widget.onClosed?.call();
    }
  }
}
