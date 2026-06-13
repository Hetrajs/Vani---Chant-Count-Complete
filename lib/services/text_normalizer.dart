/// Normalizes mantra text for fuzzy matching.
///
/// Pipeline:
///   1. Trim & lowercase
///   2. Devanagari Unicode → approximate Latin transliteration
///   3. Remove punctuation and diacritics
///   4. Collapse whitespace
class TextNormalizer {
  TextNormalizer._();

  /// Devanagari vowel → Latin mapping
  static const Map<String, String> _devanagariToLatin = {
    'अ': 'a', 'आ': 'aa', 'इ': 'i', 'ई': 'ii', 'उ': 'u', 'ऊ': 'uu',
    'ए': 'e', 'ऐ': 'ai', 'ओ': 'o', 'औ': 'au', 'अं': 'an', 'अः': 'ah',
    'ऋ': 'ri',
    // Consonants
    'क': 'ka', 'ख': 'kha', 'ग': 'ga', 'घ': 'gha', 'ङ': 'nga',
    'च': 'cha', 'छ': 'chha', 'ज': 'ja', 'झ': 'jha', 'ञ': 'nya',
    'ट': 'ta', 'ठ': 'tha', 'ड': 'da', 'ढ': 'dha', 'ण': 'na',
    'त': 'ta', 'थ': 'tha', 'द': 'da', 'ध': 'dha', 'न': 'na',
    'प': 'pa', 'फ': 'pha', 'ब': 'ba', 'भ': 'bha', 'म': 'ma',
    'य': 'ya', 'र': 'ra', 'ल': 'la', 'व': 'va',
    'श': 'sha', 'ष': 'sha', 'स': 'sa', 'ह': 'ha',
    'क्ष': 'ksha', 'त्र': 'tra', 'ज्ञ': 'gya',
    // Matras (vowel diacritics)
    'ा': 'aa', 'ि': 'i', 'ी': 'ii', 'ु': 'u', 'ू': 'uu',
    'े': 'e', 'ै': 'ai', 'ो': 'o', 'ौ': 'au',
    'ं': 'n', 'ः': 'h', 'ँ': 'n', '्': '',
    // OM symbol
    'ॐ': 'om',
    // Numerals
    '०': '0', '१': '1', '२': '2', '३': '3', '४': '4',
    '५': '5', '६': '6', '७': '7', '८': '8', '९': '9',
    // Punctuation-like
    '।': ' ', '॥': ' ', '॰': ' ',
  };

  /// Normalize a text string for fuzzy comparison.
  static String normalize(String input) {
    if (input.isEmpty) return '';

    String result = input.trim().toLowerCase();

    // Translate Devanagari → Latin (longest match first)
    final sortedKeys = _devanagariToLatin.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));

    for (final key in sortedKeys) {
      result = result.replaceAll(key, _devanagariToLatin[key]!);
    }

    // Remove any remaining non-ASCII letters/digits/spaces
    result = result.replaceAll(RegExp(r'[^\x00-\x7F]'), ' ');

    // Remove punctuation (keep letters, digits, spaces)
    result = result.replaceAll(RegExp(r"[^a-z0-9\s]"), '');

    // Collapse whitespace
    result = result.replaceAll(RegExp(r'\s+'), ' ').trim();

    return result;
  }

  /// Extracts keywords (unique words ≥ 3 chars) from a normalized string.
  static Set<String> keywords(String normalized) {
    return normalized
        .split(' ')
        .where((w) => w.length >= 3)
        .toSet();
  }
}
