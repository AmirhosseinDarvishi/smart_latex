import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_latex/smart_latex.dart';

Widget _wrap(Widget child) =>
    MaterialApp(home: Scaffold(body: Center(child: child)));

void main() {
  group('accessibility', () {
    testWidgets('SmartMath exposes a spoken semantics label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_wrap(const SmartMath(r'\frac{a}{b}')));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('a over b'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a custom semanticLabel overrides the generated one',
        (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_wrap(
        const SmartMath(r'\frac{a}{b}', semanticLabel: 'the fraction'),
      ));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('the fraction'), findsOneWidget);
      handle.dispose();
    });
  });

  group('copy to clipboard', () {
    testWidgets('SmartMath long-press copies LaTeX when copyable',
        (tester) async {
      String? copied;
      await tester.pumpWidget(_wrap(
        SmartMath(r'x^2', copyable: true, onCopied: (v) => copied = v),
      ));
      await tester.pumpAndSettle();
      await tester.longPress(find.byType(SmartMath));
      await tester.pump(const Duration(seconds: 1));
      expect(copied, r'x^2');
    });
  });

  group('image export', () {
    testWidgets('captureLatexPng returns PNG bytes for a mounted boundary',
        (tester) async {
      final key = GlobalKey();
      await tester.pumpWidget(_wrap(SmartMath(r'x^2', boundaryKey: key)));
      await tester.pumpAndSettle();

      Uint8List? bytes;
      await tester.runAsync(() async {
        bytes = await captureLatexPng(key, pixelRatio: 1.0);
      });

      expect(bytes, isNotNull);
      // PNG file signature.
      expect(
        bytes!.sublist(0, 8),
        [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A],
      );
    });

    testWidgets('captureLatexPng returns null for an unattached key',
        (tester) async {
      final key = GlobalKey();
      final bytes = await captureLatexPng(key);
      expect(bytes, isNull);
    });
  });
}
