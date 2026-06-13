import 'package:string_similarity/string_similarity.dart';
import 'text_normalizer.dart';

/// Result of a single match evaluation.
class MatchResult {
  const MatchResult({
    required this.score,
    required this.isMatch,
    required this.normalizedSpoken,
    required this.normalizedTarget,
  });

  final double score;
  final bool isMatch;
  final String normalizedSpoken;
  final String normalizedTarget;
}

/// Evaluates whether a spoken transcript matches a stored mantra text.
///
/// Algorithm:
///   1. Normalize both strings (Devanagari→Latin, lowercase, strip punct)
///   2. Compute Jaro-Winkler similarity via string_similarity package
///   3. Also run a keyword-overlap check as secondary signal
///   4. Gate against cooldown (1.5 s default)
class MatchService {
  MatchService({
    this.threshold = 0.80,
    this.cooldownMs = 1500,
  });

  final double threshold;
  final int cooldownMs;

  DateTime? _lastMatchTime;

  /// Pre-normalizes the stored mantra text so it is only computed once
  /// per session start — call this when the session begins.
  late final String _normalizedTarget;
  late final Set<String> _targetKeywords;

  void setTarget(String mantraText) {
    _normalizedTarget = TextNormalizer.normalize(mantraText);
    _targetKeywords = TextNormalizer.keywords(_normalizedTarget);
    _lastMatchTime = null;
  }

  /// Evaluate a spoken transcript against the stored target.
  ///
  /// Returns a [MatchResult] with `isMatch = true` only when:
  ///   - similarity ≥ threshold, AND
  ///   - cooldown period has elapsed since the last match
  MatchResult evaluate(String spokenTranscript) {
    final normalizedSpoken = TextNormalizer.normalize(spokenTranscript);

    if (normalizedSpoken.isEmpty || _normalizedTarget.isEmpty) {
      return MatchResult(
        score: 0.0,
        isMatch: false,
        normalizedSpoken: normalizedSpoken,
        normalizedTarget: _normalizedTarget,
      );
    }

    // Primary: Jaro-Winkler similarity
    double score = _normalizedTarget.similarityTo(normalizedSpoken);

    // Secondary boost: keyword overlap ratio
    // Useful when the mantra is long and only a portion is recognised
    final spokenKeywords = TextNormalizer.keywords(normalizedSpoken);
    if (_targetKeywords.isNotEmpty && spokenKeywords.isNotEmpty) {
      final overlap =
          spokenKeywords.intersection(_targetKeywords).length /
              _targetKeywords.length;
      // Weighted blend: 60% string similarity + 40% keyword overlap
      score = score * 0.6 + overlap * 0.4;
    }

    final aboveThreshold = score >= threshold;

    // Cooldown gate
    bool cooldownPassed = true;
    if (_lastMatchTime != null) {
      final elapsed = DateTime.now().difference(_lastMatchTime!).inMilliseconds;
      cooldownPassed = elapsed >= cooldownMs;
    }

    final isMatch = aboveThreshold && cooldownPassed;
    if (isMatch) {
      _lastMatchTime = DateTime.now();
    }

    return MatchResult(
      score: score,
      isMatch: isMatch,
      normalizedSpoken: normalizedSpoken,
      normalizedTarget: _normalizedTarget,
    );
  }

  /// Reset cooldown (e.g. when session resumes after pause)
  void resetCooldown() => _lastMatchTime = null;

  /// Force reset for test recitation mode
  void resetForTest() {
    _lastMatchTime = null;
  }
}
