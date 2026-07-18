import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Captures a rendered formula as PNG bytes.
///
/// Pass the [GlobalKey] of a [RepaintBoundary] that wraps the math you want to
/// export. `SmartMath` wraps its output in a boundary automatically when you
/// give it a `boundaryKey`, so the typical flow is:
///
/// ```dart
/// final key = GlobalKey();
/// // ...
/// SmartMath(r'e^{i\pi} + 1 = 0', boundaryKey: key);
/// // ...
/// final png = await captureLatexPng(key);
/// // hand `png` to share_plus, write it to a file, etc.
/// ```
///
/// The boundary must be mounted and painted at least once, so call this from a
/// user gesture or after the first frame — not synchronously inside `build`.
///
/// [pixelRatio] controls the output resolution: `3.0` yields crisp output on
/// high-density screens. Returns `null` if the key is not attached to a
/// [RenderRepaintBoundary].
Future<Uint8List?> captureLatexPng(
  GlobalKey key, {
  double pixelRatio = 3.0,
}) async {
  final boundary = key.currentContext?.findRenderObject();
  if (boundary is! RenderRepaintBoundary) return null;

  final image = await boundary.toImage(pixelRatio: pixelRatio);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data?.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}
