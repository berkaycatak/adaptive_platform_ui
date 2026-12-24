import 'dart:io';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';

/// Native iOS 26 slider implementation using platform views
///
/// This slider uses UIKit platform views to render native iOS 26 UISlider
/// designs. It communicates with the native iOS side via platform channels.
///
/// Features:
/// - Native iOS 26 slider animations
/// - Haptic feedback
/// - Native gesture handling (draggable)
/// - Automatic light/dark mode support
class IOS26Slider extends StatefulWidget {
  /// Creates an iOS 26 style slider
  const IOS26Slider({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    this.min = 0.0,
    this.max = 1.0,
    this.activeColor,
    this.thumbColor,
  });

  /// The currently selected value for this slider
  final double value;

  /// Called when the user is selecting a new value for the slider by dragging
  final ValueChanged<double>? onChanged;

  /// Called when the user starts selecting a new value for the slider
  final ValueChanged<double>? onChangeStart;

  /// Called when the user is done selecting a new value for the slider
  final ValueChanged<double>? onChangeEnd;

  /// The minimum value the user can select
  final double min;

  /// The maximum value the user can select
  final double max;

  /// The color of the track when the slider is active
  final Color? activeColor;

  /// The color of the thumb
  final Color? thumbColor;

  @override
  State<IOS26Slider> createState() => _IOS26SliderState();
}

class _IOS26SliderState extends State<IOS26Slider> {
  static int _nextId = 0;
  late final int _id;
  late final MethodChannel _channel;
  bool? _lastIsDark;

  @override
  void initState() {
    super.initState();
    _id = _nextId++;
    _channel = MethodChannel('adaptive_platform_ui/ios26_slider_$_id');
    _channel.setMethodCallHandler(_handleMethod);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncBrightnessIfNeeded();
  }

  @override
  void dispose() {
    _channel.setMethodCallHandler(null);
    super.dispose();
  }

  Future<void> _syncBrightnessIfNeeded() async {
    final isDark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    if (_lastIsDark != isDark) {
      try {
        await _channel.invokeMethod('setBrightness', {'isDark': isDark});
        _lastIsDark = isDark;
      } catch (e) {
        // Ignore errors if platform view is not yet ready
      }
    }
  }

  Future<dynamic> _handleMethod(MethodCall call) async {
    switch (call.method) {
      case 'valueChanged':
        final value = call.arguments['value'] as double;
        if (widget.onChanged != null) {
          widget.onChanged!(value);
        }
        break;
      case 'changeStart':
        final value = call.arguments['value'] as double;
        if (widget.onChangeStart != null) {
          widget.onChangeStart!(value);
        }
        break;
      case 'changeEnd':
        final value = call.arguments['value'] as double;
        if (widget.onChangeEnd != null) {
          widget.onChangeEnd!(value);
        }
        break;
    }
  }

  @override
  void didUpdateWidget(IOS26Slider oldWidget) {
    super.didUpdateWidget(oldWidget);

    // UISlider clamps a new value to its current range.
    if (oldWidget.min != widget.min || oldWidget.max != widget.max) {
      _channel.invokeMethod('setRange', {'min': widget.min, 'max': widget.max});
    }
    if (oldWidget.value != widget.value) {
      _channel.invokeMethod('setValue', {'value': widget.value});
    }

    if (oldWidget.activeColor != widget.activeColor) {
      _channel.invokeMethod('setActiveColor', {
        'color': widget.activeColor?.toARGB32(),
      });
    }

    if (oldWidget.thumbColor != widget.thumbColor) {
      _channel.invokeMethod('setThumbColor', {
        'color': widget.thumbColor?.toARGB32(),
      });
    }

    // Update enabled state
    if ((oldWidget.onChanged == null) != (widget.onChanged == null)) {
      _channel.invokeMethod('setEnabled', {
        'enabled': widget.onChanged != null,
      });
    }
  }

  Map<String, dynamic> _buildCreationParams() {
    return {
      'id': _id,
      'value': widget.value,
      'min': widget.min,
      'max': widget.max,
      'enabled': widget.onChanged != null,
      if (widget.activeColor != null)
        'activeColor': widget.activeColor!.toARGB32(),
      if (widget.thumbColor != null)
        'thumbColor': widget.thumbColor!.toARGB32(),
      'isDark': MediaQuery.platformBrightnessOf(context) == Brightness.dark,
    };
  }

  @override
  Widget build(BuildContext context) {
    // Only use native implementation on iOS
    if (!kIsWeb && Platform.isIOS) {
      final platformView = UiKitView(
        viewType: 'adaptive_platform_ui/ios26_slider',
        creationParams: _buildCreationParams(),
        creationParamsCodec: const StandardMessageCodec(),
        gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
          Factory<HorizontalDragGestureRecognizer>(
            () => HorizontalDragGestureRecognizer(),
          ),
          Factory<TapGestureRecognizer>(() => TapGestureRecognizer()),
        },
      );

      return SizedBox(
        height: 31, // Standard iOS slider height
        child: platformView,
      );
    }

    // Fallback to CupertinoSlider on other platforms
    return CupertinoSlider(
      value: widget.value,
      onChanged: widget.onChanged,
      onChangeStart: widget.onChangeStart,
      onChangeEnd: widget.onChangeEnd,
      min: widget.min,
      max: widget.max,
      activeColor: widget.activeColor,
      thumbColor: widget.thumbColor ?? CupertinoColors.white,
    );
  }
}
