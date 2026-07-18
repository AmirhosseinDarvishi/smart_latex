import 'package:flutter_test/flutter_test.dart';
import 'package:smart_latex/smart_latex.dart';

void main() {
  group('latexToSpeech', () {
    test('reads fractions as "over"', () {
      expect(latexToSpeech(r'\frac{a}{b}'), 'a over b');
    });

    test('reads nested fractions', () {
      expect(latexToSpeech(r'\frac{\frac{1}{2}}{3}'), '1 over 2 over 3');
    });

    test('reads squared and cubed powers', () {
      expect(latexToSpeech(r'x^2'), 'x squared');
      expect(latexToSpeech(r'x^3'), 'x cubed');
    });

    test('reads generic powers', () {
      expect(latexToSpeech(r'x^{n+1}'), 'x to the power of n plus 1');
    });

    test('reads roots', () {
      expect(latexToSpeech(r'\sqrt{2}'), 'square root of 2');
    });

    test('reads subscripts', () {
      expect(latexToSpeech(r'x_1'), 'x subscript 1');
    });

    test('reads operators and Greek letters', () {
      expect(latexToSpeech(r'\pi r^2'), 'pi r squared');
      expect(latexToSpeech(r'a \times b'), 'a times b');
      expect(latexToSpeech(r'\alpha \le \beta'),
          'alpha less than or equal to beta');
    });

    test('prefers the longer command (\\leq over \\le)', () {
      expect(latexToSpeech(r'a \leq b'), 'a less than or equal to b');
    });

    test('strips unknown commands instead of leaking backslashes', () {
      final out = latexToSpeech(r'\unknownmacro{x}');
      expect(out.contains(r'\'), isFalse);
      expect(out.contains('{'), isFalse);
    });

    test('falls back to the trimmed input when nothing is recognised', () {
      expect(latexToSpeech('   '), '');
    });
  });
}
