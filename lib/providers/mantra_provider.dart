import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/mantra.dart';
import '../../data/repositories/mantra_repository.dart';

/// Provides the MantraRepository singleton
final mantraRepositoryProvider = Provider<MantraRepository>(
  (ref) => MantraRepository(),
);

/// Async state for the full mantra list
final mantraListProvider =
    AsyncNotifierProvider<MantraListNotifier, List<Mantra>>(
  MantraListNotifier.new,
);

class MantraListNotifier extends AsyncNotifier<List<Mantra>> {
  MantraRepository get _repo => ref.read(mantraRepositoryProvider);

  @override
  Future<List<Mantra>> build() => _repo.getAll();

  Future<void> add({
    required String name,
    required String text,
    required int targetCount,
  }) async {
    final mantra = await _repo.insert(
      name: name,
      text: text,
      targetCount: targetCount,
    );
    state = AsyncData([...state.value ?? [], mantra]);
  }

  Future<void> save(Mantra mantra) async {
    await _repo.update(mantra);
    state = AsyncData(
      (state.value ?? []).map((m) => m.id == mantra.id ? mantra : m).toList(),
    );
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    state = AsyncData(
      (state.value ?? []).where((m) => m.id != id).toList(),
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _repo.getAll());
  }
}

/// Provides the last completed date for a specific mantra card
final mantraLastCompletedProvider = FutureProvider.family<DateTime?, String>(
  (ref, mantraId) async {
    final repo = ref.read(mantraRepositoryProvider);
    return repo.getLastCompletedAt(mantraId);
  },
);
