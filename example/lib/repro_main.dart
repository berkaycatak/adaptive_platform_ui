// TEMP DRIVER: shows the display and viewport numbers that decide the
// toolbar's "windowed" inset. Delete before finishing.
import 'dart:io';
import 'package:flutter/material.dart';

void main() => runApp(const _App());

class _App extends StatelessWidget {
  const _App();
  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Builder(
      builder: (context) {
        final d = View.of(context).display;
        final mq = MediaQuery.of(context);
        final vp = mq.size * mq.devicePixelRatio;
        final ls = d.size.longestSide / vp.longestSide;
        final ss = d.size.shortestSide / vp.shortestSide;
        final text =
            'display.size ${d.size}\ndisplay.dpr ${d.devicePixelRatio}\n'
            'mq.size ${mq.size}  dpr ${mq.devicePixelRatio}\n'
            'viewport px $vp\nlong ${ls.toStringAsFixed(4)} short ${ss.toStringAsFixed(4)}\n'
            'windowed? ${((ls / ss) - 1).abs() > 0.005}\n'
            'padding ${mq.padding}\nos ${Platform.operatingSystemVersion}';
        // ignore: avoid_print
        print('WINDOWCHECK\n$text');
        return Scaffold(
          body: Center(child: Text(text, style: const TextStyle(fontSize: 18))),
        );
      },
    ),
  );
}
