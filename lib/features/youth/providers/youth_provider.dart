import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/youth_model.dart';
import '../services/youth_service.dart';

// Yagona manba: YouthNotifier AsyncValue saqlaydi — loading/error holatlari bilan
class YouthNotifier extends StateNotifier<AsyncValue<List<YouthModel>>> {
  YouthNotifier() : super(const AsyncLoading()) {
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    state = const AsyncLoading();
    try {
      final result = await YouthService.getList(limit: 100);
      if (mounted) state = AsyncData(result.items);
    } catch (e, st) {
      if (mounted) state = AsyncError(e, st);
    }
  }

  Future<void> refresh() => _load();

  Future<void> updateYouth(
    String id, {
    String? phone,
    String? notes,
  }) async {
    final current = state.valueOrNull;
    if (current == null) return;

    // Optimistik yangilanish
    state = AsyncData(current.map((y) {
      if (y.id == id) return y.copyWith(phone: phone, notes: notes);
      return y;
    }).toList());

    try {
      final updated = await YouthService.update(id, contact: phone, notes: notes);
      final latest = state.valueOrNull;
      if (mounted && latest != null) {
        state = AsyncData(latest.map((y) => y.id == id ? updated : y).toList());
      }
    } catch (_) {
      await _load();
      rethrow;
    }
  }
}

final youthNotifierProvider =
    StateNotifierProvider<YouthNotifier, AsyncValue<List<YouthModel>>>(
  (_) => YouthNotifier(),
);

// youthListProvider — youthNotifierProvider dan oladi, alohida API call yo'q
final youthListProvider = Provider<AsyncValue<List<YouthModel>>>((ref) {
  return ref.watch(youthNotifierProvider);
});

// Detail page uchun — youthNotifierProvider dan id bo'yicha
final youthByIdProvider =
    Provider.autoDispose.family<YouthModel?, String>((ref, id) {
  final list = ref.watch(youthNotifierProvider).valueOrNull ?? [];
  try {
    return list.firstWhere((y) => y.id == id);
  } catch (_) {
    return null;
  }
});
