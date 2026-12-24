import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../adaptive_context_menu.dart';

/// Native iOS 26 context menu: a transparent platform view over [child] runs a
/// `UIContextMenuInteraction`, lifting a snapshot of [child] as the preview.
class IOS26ContextMenu extends StatefulWidget {
  /// Creates a native context menu around [child]
  const IOS26ContextMenu({
    super.key,
    required this.actions,
    required this.child,
  });

  /// Menu items shown on long press
  final List<AdaptiveContextMenuAction> actions;

  /// The widget that opens the menu and is lifted as the preview
  final Widget child;

  @override
  State<IOS26ContextMenu> createState() => _IOS26ContextMenuState();
}

class _IOS26ContextMenuState extends State<IOS26ContextMenu> {
  final _boundaryKey = GlobalKey();
  MethodChannel? _channel;
  bool? _lastIsDark;
  late Map<String, Object> _actions = _actionParams();
  late String _configuration = jsonEncode(_actions);

  bool get _isDark =>
      MediaQuery.platformBrightnessOf(context) == Brightness.dark;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncBrightnessIfNeeded();
  }

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  Map<String, Object> _actionParams() => {
    'labels': widget.actions.map((a) => a.title).toList(),
    'sfSymbols': widget.actions
        .map((a) => a.icon is String ? a.icon as String : '')
        .toList(),
    'enabled': widget.actions.map((a) => !a.isDisabled).toList(),
    'isDestructive': widget.actions.map((a) => a.isDestructive).toList(),
  };

  @override
  void didUpdateWidget(IOS26ContextMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    // UIKit reads action attributes only when the view is created. Retire
    // its channel immediately so late selections cannot target new actions.
    final actions = _actionParams();
    final configuration = jsonEncode(actions);
    if (_configuration != configuration) {
      _channel?.setMethodCallHandler(null);
      _channel = null;
      _actions = actions;
      _configuration = configuration;
    }
  }

  @override
  Widget build(BuildContext context) {
    final configuration = _configuration;
    return Listener(
      onPointerDown: (_) => _sendPreview(),
      child: _ChildFirstHitTestStack(
        children: [
          RepaintBoundary(key: _boundaryKey, child: widget.child),
          Positioned.fill(
            child: UiKitView(
              key: ValueKey(configuration),
              viewType: 'adaptive_platform_ui/ios26_context_menu',
              creationParams: <String, dynamic>{..._actions, 'isDark': _isDark},
              creationParamsCodec: const StandardMessageCodec(),
              hitTestBehavior: PlatformViewHitTestBehavior.translucent,
              gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                Factory<LongPressGestureRecognizer>(
                  () => LongPressGestureRecognizer(),
                ),
              },
              onPlatformViewCreated: (id) {
                if (mounted && _configuration == configuration) _onCreated(id);
              },
            ),
          ),
        ],
      ),
    );
  }

  void _onCreated(int id) {
    _channel = MethodChannel('adaptive_platform_ui/ios26_context_menu_$id')
      ..setMethodCallHandler(_onMethodCall);
    _lastIsDark = _isDark;
  }

  Future<dynamic> _onMethodCall(MethodCall call) async {
    if (call.method == 'itemSelected') {
      final index = (call.arguments as Map?)?['index'];
      if (index is! int || index < 0 || index >= widget.actions.length) {
        return null;
      }
      final action = widget.actions[index];
      if (!action.isDisabled) action.onPressed();
    }
    return null;
  }

  /// Snapshots the child on touch-down. Flutter holds the touch until the long
  /// press is recognised, so the image is on the native side before the menu opens.
  Future<void> _sendPreview() async {
    final channel = _channel;
    final boundary =
        _boundaryKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (channel == null || boundary == null) return;
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (bytes == null) return;
    try {
      await channel.invokeMethod('setPreview', {
        'image': bytes.buffer.asUint8List(),
      });
    } catch (_) {}
  }

  Future<void> _syncBrightnessIfNeeded() async {
    final channel = _channel;
    if (channel == null || _lastIsDark == _isDark) return;
    _lastIsDark = _isDark;
    try {
      await channel.invokeMethod('setBrightness', {'isDark': _lastIsDark});
    } catch (_) {}
  }
}

/// Paints the platform view on top but hit tests [child] first, so its
/// recognizers join the arena before the platform view's. A plain tap then goes
/// to the child, and the native menu still gets the touch once a long press wins.
class _ChildFirstHitTestStack extends Stack {
  const _ChildFirstHitTestStack({super.children})
    : super(fit: StackFit.passthrough);

  @override
  RenderStack createRenderObject(BuildContext context) =>
      _RenderChildFirstHitTestStack(
        fit: fit,
        textDirection: Directionality.maybeOf(context),
      );
}

class _RenderChildFirstHitTestStack extends RenderStack {
  _RenderChildFirstHitTestStack({super.fit, super.textDirection});

  // Tests every child, even after a hit, so the platform view always gets the
  // pointer down. Without it the engine drops the touch and long press breaks.
  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    var isHit = false;
    var child = firstChild;
    while (child != null) {
      final parentData = child.parentData! as StackParentData;
      final hitChild = child;
      isHit =
          result.addWithPaintOffset(
            offset: parentData.offset,
            position: position,
            hitTest: (result, transformed) =>
                hitChild.hitTest(result, position: transformed),
          ) ||
          isHit;
      child = parentData.nextSibling;
    }
    return isHit;
  }
}
