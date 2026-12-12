import 'package:flutter/widgets.dart';

/// Whether the app runs in a window smaller than the display, as under iPadOS
/// multitasking, where the system's window controls take the leading corner
/// of the top bar.
///
/// The engine reports the display in native pixels and the viewport as
/// logical pixels times the device pixel ratio. The two differ by a uniform
/// factor on an iPhone with Display Zoom on, on the Plus phones (rendered at
/// 3x and downsampled) and on an iPad set to "More Space": both axes scale
/// alike, so the viewport keeps the display's shape. A window changes the
/// shape, so only a difference between the two axes' scale factors counts.
/// A window that happens to keep the display's exact proportions is missed.
///
/// A window is never larger than its display. On the open iPhone Duo the
/// engine still reports the cover display's size while the app fills the
/// larger inner display, so a viewport that exceeds the display in either
/// axis is full screen, whatever its shape.
bool isWindowedDisplay(BuildContext context) {
  final display = View.of(context).display.size;
  final viewport =
      MediaQuery.sizeOf(context) * MediaQuery.devicePixelRatioOf(context);
  if (display.isEmpty || viewport.isEmpty) return false;
  if (viewport.longestSide > display.longestSide ||
      viewport.shortestSide > display.shortestSide) {
    return false;
  }
  final longScale = display.longestSide / viewport.longestSide;
  final shortScale = display.shortestSide / viewport.shortestSide;
  return (longScale / shortScale - 1).abs() > 0.005;
}
