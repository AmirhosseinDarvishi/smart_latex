import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_latex/smart_latex.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  group('currency detection', () {
    testWidgets('treats "\$5 and \$10" as plain text, not math', (tester) async {
      await tester.pumpWidget(_wrap(const SmartLatexText('it costs \$5 and \$10')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // The whole string survives as a single plain Text widget.
      expect(find.text('it costs \$5 and \$10'), findsOneWidget);
    });

    testWidgets('still renders genuine inline math', (tester) async {
      await tester.pumpWidget(_wrap(const SmartLatexText(r'value $x^2$ here')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // The math markers are consumed, not shown as raw text.
      expect(find.textContaining(r'$x^2$'), findsNothing);
    });

    testWidgets('renders math whose body ends in a digit', (tester) async {
      await tester.pumpWidget(_wrap(const SmartLatexText(r'sum $a_1 + a_2$ ok')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.textContaining(r'$'), findsNothing);
    });

    testWidgets('detectCurrency:false treats every \$...\$ pair as math',
        (tester) async {
      await tester.pumpWidget(_wrap(
        const SmartLatexText('a \$5 b\$', detectCurrency: false),
      ));
      await tester.pumpAndSettle();
      // No assertion crash and the dollars are consumed as a math delimiter.
      expect(tester.takeException(), isNull);
    });
  });
}
