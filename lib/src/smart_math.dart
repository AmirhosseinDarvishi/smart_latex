import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'math/flutter_math.dart';
import 'sanitizer.dart';
import 'speech.dart';

/// Renders a single LaTeX math expression (no surrounding plain text).
///
/// Use this when the whole string is one formula. For mixed text + math use
/// `SmartLatexText` instead.
///
/// The input is cleaned with [sanitizeLatex] (unless [sanitize] is `false`)
/// and only the font size and color of [style] are forwarded to the renderer
/// to keep KaTeX metrics independent of the surrounding theme.
///
/// The rendered formula carries an accessible [Semantics] label derived from
/// the expression (see [latexToSpeech]), can be copied to the clipboard on long
/// press ([copyable]), and can be exported to a PNG via [captureLatexPng] when a
/// [boundaryKey] is supplied.
class SmartMath extends StatelessWidget {
  const SmartMath(
    this.expression, {
    super.key,
    this.style,
    this.display = false,
    this.sanitize = true,
    this.sanitizeOptions = const LatexSanitizeOptions(),
    this.scrollable = true,
    this.textScaler,
    this.errorBuilder,
    this.boundaryKey,
    this.copyable = false,
    this.onCopied,
    this.semanticLabel,
  });

  /// The LaTeX expression, without delimiters (no surrounding `$`).
  final String expression;

  /// Base style. Only `fontSize` and `color` are used by the renderer.
  final TextStyle? style;

  /// Render in display style (larger, centered) instead of inline style.
  final bool display;

  /// Whether to run [sanitizeLatex] on [expression].
  final bool sanitize;

  /// Options for [sanitizeLatex] when [sanitize] is `true`.
  final LatexSanitizeOptions sanitizeOptions;

  /// Wrap in a horizontal scroll view so wide expressions don't overflow.
  final bool scrollable;

  /// Scale factor applied to the rendered math. Defaults to the ambient
  /// [MediaQuery] text scaler.
  final TextScaler? textScaler;

  /// Builds the fallback widget when rendering fails. Receives the sanitized
  /// expression. Defaults to showing it as plain selectable text.
  final Widget Function(BuildContext context, String expression)? errorBuilder;

  /// When supplied, the formula is wrapped in a [RepaintBoundary] keyed by this
  /// value so it can be exported with `captureLatexPng(boundaryKey)`.
  final GlobalKey? boundaryKey;

  /// Copy the (sanitized) LaTeX source to the clipboard on long press.
  final bool copyable;

  /// Called with the copied source after a [copyable] long-press copy, e.g. to
  /// show a confirmation. Has no effect unless [copyable] is `true`.
  final ValueChanged<String>? onCopied;

  /// Overrides the auto-generated accessibility label. When `null`, the label
  /// is produced from the expression by [latexToSpeech].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style.merge(style);
    final scaler = textScaler ?? MediaQuery.textScalerOf(context);
    final content = sanitize
        ? sanitizeLatex(expression, options: sanitizeOptions)
        : expression;

    final math = Math.tex(
      content,
      mathStyle: display ? MathStyle.display : MathStyle.text,
      textScaleFactor: scaler.scale(1),
      textStyle: TextStyle(fontSize: base.fontSize, color: base.color),
      onErrorFallback: (_) =>
          errorBuilder?.call(context, content) ??
          SelectableText(content, style: base),
    );

    Widget result = Directionality(
      textDirection: TextDirection.ltr,
      child: UnconstrainedBox(child: math),
    );

    if (boundaryKey != null) {
      result = RepaintBoundary(key: boundaryKey, child: result);
    }

    if (scrollable) {
      result = SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: result,
      );
    }

    if (copyable) {
      result = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onLongPress: () {
          Clipboard.setData(ClipboardData(text: content));
          onCopied?.call(content);
        },
        child: result,
      );
    }

    return Semantics(
      container: true,
      label: semanticLabel ?? latexToSpeech(content),
      child: ExcludeSemantics(child: result),
    );
  }
}
