import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/session_repository.dart';
import 'session_provider.dart';

/// Provides live session statistics (total, completed, streak).
/// Invalidated whenever a session is saved (watch activeSessionProvider for null
/// transition = session ended).
final sessionStatsProvider = FutureProvider<SessionStats>((ref) async {
  // Re-run whenever a session ends (state goes null → data flushed to DB)
  ref.watch(activeSessionProvider);
  final repo = ref.read(sessionRepositoryProvider);
  return repo.getStats();
});
