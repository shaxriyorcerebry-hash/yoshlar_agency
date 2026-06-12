import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/youth_model.dart';
import '../services/youth_service.dart';

// YouthListScreen uchun — autoDispose o'chirilgan: ekran rebuild bo'lganda qayta fetch qilmaydi
final youthListProvider = FutureProvider<List<YouthModel>>((ref) async {
  final result = await YouthService.getList(limit: 200);
  return result.items;
});

// Detail page uchun
final youthByIdProvider =
    FutureProvider.autoDispose.family<YouthModel?, String>((ref, id) async {
  try {
    return await YouthService.getById(id);
  } catch (_) {
    return null;
  }
});

// Dashboard, forms va YouthDetailScreen uchun — sync list (fon da yuklanadi)
class YouthNotifier extends StateNotifier<List<YouthModel>> {
  YouthNotifier() : super([]) {
    _load();
  }

  Future<void> _load() async {
    try {
      final result = await YouthService.getList(limit: 1000);
      if (mounted) state = result.items;
    } catch (_) {}
  }

  Future<void> refresh() => _load();

  /// phone va notes ni yangilaydi (API + local state)
  Future<void> updateYouth(
    String id, {
    String? phone,
    String? notes,
  }) async {
    // Optimistik yangilanish
    state = state.map((y) {
      if (y.id == id) return y.copyWith(phone: phone, notes: notes);
      return y;
    }).toList();

    try {
      final updated = await YouthService.update(
        id,
        contact: phone,
        notes: notes,
      );
      if (mounted) {
        state = state.map((y) => y.id == id ? updated : y).toList();
      }
    } catch (_) {
      // Xato bo'lsa qaytadan yuklaymiz
      await _load();
      rethrow;
    }
  }
}

final youthNotifierProvider =
    StateNotifierProvider<YouthNotifier, List<YouthModel>>(
  (_) => YouthNotifier(),
);
