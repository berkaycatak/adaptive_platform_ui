import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';

/// A height an `AdaptiveBottomSheet` can rest at
///
/// Like UIKit's `UISheetPresentationController.Detent`: [medium] is half the
/// available height, [large] is all of it, and [AdaptiveSheetDetent.fraction]
/// is any share of it.
@immutable
class AdaptiveSheetDetent {
  /// A detent at [fraction] of the available height, in (0, 1]
  const AdaptiveSheetDetent.fraction(this.fraction)
    : assert(fraction > 0 && fraction <= 1);

  /// Half the available height
  static const AdaptiveSheetDetent medium = AdaptiveSheetDetent.fraction(0.5);

  /// The full available height
  static const AdaptiveSheetDetent large = AdaptiveSheetDetent.fraction(1.0);

  /// Share of the available height, in (0, 1]
  final double fraction;

  @override
  bool operator ==(Object other) =>
      other is AdaptiveSheetDetent && other.fraction == fraction;

  @override
  int get hashCode => fraction.hashCode;

  @override
  String toString() => 'AdaptiveSheetDetent(${fraction.toStringAsFixed(2)})';
}

/// Wraps the sheet's scroll view in its background, given the current extent
typedef SheetChromeBuilder =
    Widget Function(BuildContext context, double extent, Widget child);

/// A sheet that rests at [detents], snaps between them and, when
/// [isDismissible], pops its route when dragged down past the smallest one
///
/// Shared by the Material sheet and `IOSBottomSheetRoute`; each draws its own
/// background with [chromeBuilder].
class DetentSheet extends StatefulWidget {
  const DetentSheet({
    super.key,
    required this.detents,
    this.initialDetent,
    this.isDismissible = true,
    this.dragHandle,
    required this.chromeBuilder,
    this.builder,
    this.scrollableBuilder,
  }) : assert(detents.length > 0),
       assert(
         (builder == null) != (scrollableBuilder == null),
         'Pass either builder or scrollableBuilder',
       );

  final List<AdaptiveSheetDetent> detents;

  final AdaptiveSheetDetent? initialDetent;

  final bool isDismissible;

  final Widget? dragHandle;

  final SheetChromeBuilder chromeBuilder;

  final WidgetBuilder? builder;

  /// Builds contents that scroll with the sheet's own controller: scrolling
  /// up grows the sheet to the next detent before the contents move, and
  /// scrolling down at the top shrinks it, as iOS and Material sheets do.
  final ScrollableWidgetBuilder? scrollableBuilder;

  /// The detents' fractions, without duplicates, smallest first
  static List<double> sizesOf(List<AdaptiveSheetDetent> detents) =>
      detents.map((d) => d.fraction).toSet().toList()..sort();

  @override
  State<DetentSheet> createState() => _DetentSheetState();
}

class _DetentSheetState extends State<DetentSheet> {
  late final ValueNotifier<double> _extent = ValueNotifier(_initialSize);
  final _controller = DraggableScrollableController();
  bool _closing = false;

  /// Fractions of the sheet's height per second above which a handle drag
  /// is a flick to the next detent rather than a drop at the nearest one.
  static const _flickVelocity = 1.0;

  List<double> get _sizes => DetentSheet.sizesOf(widget.detents);

  double get _initialSize {
    final initial = widget.initialDetent;
    assert(
      initial == null || widget.detents.contains(initial),
      'initialDetent must be one of detents',
    );
    return initial?.fraction ?? _sizes.first;
  }

  @override
  void dispose() {
    _controller.dispose();
    _extent.dispose();
    super.dispose();
  }

  void _close() {
    if (_closing) return;
    _closing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        Navigator.of(context).pop();
      }
    });
  }

  // The handle sits outside the scroll view when the contents scroll on the
  // sheet's controller, so its drags move the sheet by hand.
  void _dragHandle(DragUpdateDetails details, double height) {
    if (!_controller.isAttached || height <= 0) return;
    final min = widget.isDismissible ? 0.0 : _sizes.first;
    final size = _controller.size - details.primaryDelta! / height;
    _controller.jumpTo(size.clamp(min, _sizes.last));
  }

  void _settleHandle(DragEndDetails details, double height) {
    if (!_controller.isAttached || height <= 0) return;
    final size = _controller.size;
    final stops = [if (widget.isDismissible) 0.0, ..._sizes];
    final velocity = details.primaryVelocity! / height;
    final double target;
    if (velocity > _flickVelocity) {
      target = stops.lastWhere((s) => s < size, orElse: () => stops.first);
    } else if (velocity < -_flickVelocity) {
      target = stops.firstWhere((s) => s > size, orElse: () => stops.last);
    } else {
      target = stops.reduce(
        (a, b) => (a - size).abs() <= (b - size).abs() ? a : b,
      );
    }
    if (target <= 0) {
      _close();
      return;
    }
    _controller.animateTo(
      target,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
    );
  }

  bool _handleExtent(DraggableScrollableNotification notification) {
    _extent.value = notification.extent;
    // A dismissible sheet may be dragged down to 0; popping there, after the
    // frame, closes it without a second animation from the route.
    if (widget.isDismissible && notification.extent <= 0.001) _close();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final sizes = _sizes;
    return LayoutBuilder(
      builder: (context, constraints) {
        return NotificationListener<DraggableScrollableNotification>(
          onNotification: _handleExtent,
          child: DraggableScrollableSheet(
            controller: _controller,
            expand: false,
            initialChildSize: _initialSize,
            minChildSize: widget.isDismissible ? 0 : sizes.first,
            maxChildSize: sizes.last,
            snap: true,
            snapSizes: sizes,
            shouldCloseOnMinExtent: false,
            builder: (context, scrollController) {
              if (widget.scrollableBuilder case final scrollable?) {
                final body = Column(
                  children: [
                    if (widget.dragHandle case final handle?)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onVerticalDragUpdate: (details) =>
                            _dragHandle(details, constraints.maxHeight),
                        onVerticalDragEnd: (details) =>
                            _settleHandle(details, constraints.maxHeight),
                        child: handle,
                      ),
                    Expanded(child: scrollable(context, scrollController)),
                  ],
                );
                return ValueListenableBuilder<double>(
                  valueListenable: _extent,
                  builder: (context, extent, child) =>
                      widget.chromeBuilder(context, extent, child!),
                  child: body,
                );
              }
              final scrollView = CustomScrollView(
                controller: scrollController,
                physics: const ClampingScrollPhysics(),
                slivers: [
                  if (widget.dragHandle != null)
                    SliverToBoxAdapter(child: widget.dragHandle),
                  // The contents fill what the handle leaves of the sheet.
                  // Below the smallest detent they keep that detent's height
                  // and slide off screen instead of being squashed.
                  SliverLayoutBuilder(
                    builder: (context, sliver) {
                      final remaining =
                          sliver.viewportMainAxisExtent -
                          sliver.precedingScrollExtent;
                      final hidden =
                          math.max(0.0, sizes.first - _extent.value) *
                          constraints.maxHeight;
                      return SliverToBoxAdapter(
                        child: SizedBox(
                          height: math.max(0, remaining + hidden),
                          child: Builder(builder: widget.builder!),
                        ),
                      );
                    },
                  ),
                ],
              );
              return ValueListenableBuilder<double>(
                valueListenable: _extent,
                builder: (context, extent, child) =>
                    widget.chromeBuilder(context, extent, child!),
                child: scrollView,
              );
            },
          ),
        );
      },
    );
  }
}

/// The iOS sheet grabber: a short rounded bar at the top of the sheet
class SheetGrabber extends StatelessWidget {
  const SheetGrabber({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 5, bottom: 10),
      child: Center(
        child: Container(
          width: 36,
          height: 5,
          decoration: BoxDecoration(
            color: CupertinoDynamicColor.resolve(
              CupertinoColors.tertiaryLabel,
              context,
            ),
            borderRadius: BorderRadius.circular(2.5),
          ),
        ),
      ),
    );
  }
}
