import 'package:cupertino_ui/cupertino_ui.dart';

/// Shares interaction and semantics without changing the size of the glyph.
class IOSSelectionControl extends StatefulWidget {
  const IOSSelectionControl({
    super.key,
    required this.checked,
    required this.onTap,
    required this.child,
    this.mixed,
    this.inGroup = false,
  });

  final bool checked;
  final bool? mixed;
  final bool inGroup;
  final VoidCallback? onTap;
  final Widget child;

  @override
  State<IOSSelectionControl> createState() => _IOSSelectionControlState();
}

class _IOSSelectionControlState extends State<IOSSelectionControl> {
  bool _showFocus = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      container: true,
      enabled: enabled,
      checked: widget.checked,
      mixed: widget.mixed,
      inMutuallyExclusiveGroup: widget.inGroup,
      child: FocusableActionDetector(
        enabled: enabled,
        onShowFocusHighlight: (show) => setState(() => _showFocus = show),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: SizedBox.square(
            dimension: kMinInteractiveDimensionCupertino,
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: widget.inGroup ? BoxShape.circle : BoxShape.rectangle,
                  borderRadius: widget.inGroup
                      ? null
                      : BorderRadius.circular(6),
                  border: enabled && _showFocus
                      ? Border.all(
                          color: CupertinoTheme.of(context).primaryColor,
                          width: 2,
                          strokeAlign: BorderSide.strokeAlignOutside,
                        )
                      : null,
                ),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
