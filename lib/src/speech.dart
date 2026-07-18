/// Best-effort conversion of a LaTeX expression into a spoken-language phrase.
///
/// The result is intended for accessibility: it is attached as the semantic
/// label of rendered math so screen readers announce something meaningful
/// instead of an opaque glyph. It is a heuristic, not a complete LaTeX-to-MathML
/// translator — it covers fractions, roots, powers, subscripts, common
/// operators, Greek letters and standard functions, and strips anything it does
/// not recognise.
///
/// ```dart
/// latexToSpeech(r'\frac{a}{b}');     // => 'a over b'
/// latexToSpeech(r'x^2 + 1');         // => 'x squared plus 1'
/// latexToSpeech(r'\sqrt{2}\pi');     // => 'square root of 2 pi'
/// ```
String latexToSpeech(String tex) {
  var s = tex;

  // Fractions — resolve innermost first so nested fractions read correctly.
  final frac =
      RegExp(r'\\[dt]?frac\s*\{([^{}]*)\}\s*\{([^{}]*)\}');
  while (frac.hasMatch(s)) {
    s = s.replaceAllMapped(frac, (m) => ' ${m[1]} over ${m[2]} ');
  }

  // Roots, with and without an explicit index.
  s = s.replaceAllMapped(
    RegExp(r'\\sqrt\s*\[([^\]]*)\]\s*\{([^{}]*)\}'),
    (m) => ' the ${m[1]} root of ${m[2]} ',
  );
  final sqrt = RegExp(r'\\sqrt\s*\{([^{}]*)\}');
  while (sqrt.hasMatch(s)) {
    s = s.replaceAllMapped(sqrt, (m) => ' square root of ${m[1]} ');
  }

  // Powers — special-case the common squared/cubed before the generic form.
  s = s.replaceAll(RegExp(r'\^\{?2\}?(?![0-9])'), ' squared ');
  s = s.replaceAll(RegExp(r'\^\{?3\}?(?![0-9])'), ' cubed ');
  s = s.replaceAllMapped(
    RegExp(r'\^\s*\{([^{}]*)\}'),
    (m) => ' to the power of ${m[1]} ',
  );
  s = s.replaceAllMapped(
    RegExp(r'\^\s*([0-9A-Za-z])'),
    (m) => ' to the power of ${m[1]} ',
  );

  // Subscripts.
  s = s.replaceAllMapped(
    RegExp(r'_\s*\{([^{}]*)\}'),
    (m) => ' subscript ${m[1]} ',
  );
  s = s.replaceAllMapped(
    RegExp(r'_\s*([0-9A-Za-z])'),
    (m) => ' subscript ${m[1]} ',
  );

  // Named commands — longest key first so e.g. `\leq` wins over `\le`.
  final commands = _speechCommands.keys.toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  for (final key in commands) {
    final pattern = RegExp('${key.replaceAll(r'\', r'\\')}(?![a-zA-Z])');
    s = s.replaceAll(pattern, _speechCommands[key]!);
  }

  // ASCII operators.
  _speechSymbols.forEach((symbol, word) => s = s.replaceAll(symbol, word));

  // Drop anything left over (unknown commands, braces, delimiters).
  s = s.replaceAll(RegExp(r'\\[a-zA-Z]+'), ' ');
  s = s.replaceAll(RegExp(r'[\\{}$]'), ' ');

  // Normalise whitespace.
  s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
  return s.isEmpty ? tex.trim() : s;
}

const Map<String, String> _speechCommands = {
  r'\times': ' times ', r'\div': ' divided by ',
  r'\cdot': ' times ', r'\ast': ' times ',
  r'\pm': ' plus or minus ', r'\mp': ' minus or plus ',
  r'\leq': ' less than or equal to ', r'\le': ' less than or equal to ',
  r'\geq': ' greater than or equal to ', r'\ge': ' greater than or equal to ',
  r'\neq': ' not equal to ', r'\ne': ' not equal to ',
  r'\approx': ' approximately ', r'\equiv': ' equivalent to ',
  r'\propto': ' proportional to ', r'\sim': ' similar to ',
  r'\rightarrow': ' goes to ', r'\to': ' to ', r'\leftarrow': ' from ',
  r'\Rightarrow': ' implies ', r'\Leftrightarrow': ' if and only if ',
  r'\infty': ' infinity ', r'\partial': ' partial ', r'\nabla': ' del ',
  r'\sum': ' sum of ', r'\prod': ' product of ',
  r'\int': ' integral of ', r'\oint': ' contour integral of ',
  r'\in': ' in ', r'\notin': ' not in ',
  r'\subseteq': ' subset of or equal to ', r'\subset': ' subset of ',
  r'\cup': ' union ', r'\cap': ' intersection ', r'\emptyset': ' empty set ',
  r'\forall': ' for all ', r'\exists': ' there exists ',
  r'\sin': ' sine ', r'\cos': ' cosine ', r'\tan': ' tangent ',
  r'\log': ' log ', r'\ln': ' natural log ', r'\exp': ' exponential of ',
  r'\lim': ' limit ', r'\deg': ' degrees ',
  r'\alpha': ' alpha ', r'\beta': ' beta ', r'\gamma': ' gamma ',
  r'\delta': ' delta ', r'\epsilon': ' epsilon ', r'\theta': ' theta ',
  r'\lambda': ' lambda ', r'\mu': ' mu ', r'\nu': ' nu ', r'\xi': ' xi ',
  r'\pi': ' pi ', r'\rho': ' rho ', r'\sigma': ' sigma ', r'\tau': ' tau ',
  r'\phi': ' phi ', r'\chi': ' chi ', r'\psi': ' psi ', r'\omega': ' omega ',
  r'\Gamma': ' gamma ', r'\Delta': ' delta ', r'\Theta': ' theta ',
  r'\Lambda': ' lambda ', r'\Pi': ' pi ', r'\Sigma': ' sigma ',
  r'\Phi': ' phi ', r'\Psi': ' psi ', r'\Omega': ' omega ',
  r'\cdots': ' and so on ', r'\ldots': ' and so on ', r'\dots': ' and so on ',
  r'\left': ' ', r'\right': ' ', r'\,': ' ', r'\;': ' ', r'\:': ' ', r'\!': '',
};

const Map<String, String> _speechSymbols = {
  '+': ' plus ', '-': ' minus ', '=': ' equals ',
  '<': ' less than ', '>': ' greater than ',
  '*': ' times ', '/': ' over ',
};
