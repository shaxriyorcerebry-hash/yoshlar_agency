import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/plan_model.dart';
import '../services/plan_service.dart';

// PlanListScreen uchun
final planListProvider = FutureProvider.autoDispose<List<PlanModel>>((ref) async {
  return PlanService.getList(limit: 200);
});

// YouthDetailScreen → Plans tab uchun
final plansByYouthProvider =
    FutureProvider.autoDispose.family<List<PlanModel>, String>((ref, youthId) async {
  return PlanService.getList(youthId: youthId);
});

// Dashboard va sync operatsiyalar uchun
// null = yuklanmoqda, [] = bo'sh, [...] = ma'lumot bor
class PlanNotifier extends StateNotifier<List<PlanModel>?> {
  PlanNotifier() : super(null) {
    _load();
  }

  Future<void> _load() async {
    try {
      final plans = await PlanService.getList(limit: 1000);
      if (mounted) state = plans;
    } catch (_) {
      if (mounted) state = [];
    }
  }

  Future<void> refresh() => _load();

  /// Yangi reja serverdan qaytgan natija bilan qo'shiladi
  void addFromServer(PlanModel plan) {
    final current = state ?? [];
    if (!current.any((p) => p.id == plan.id)) {
      state = [...current, plan];
    }
  }

  /// Server dan qaytgan yangilangan rejani local state ga qo'yadi
  void replaceFromServer(PlanModel plan) {
    final current = state ?? [];
    if (current.any((p) => p.id == plan.id)) {
      state = current.map((p) => p.id == plan.id ? plan : p).toList();
    } else {
      state = [...current, plan];
    }
  }

  Future<void> updatePlan(
    String id, {
    PlanStatus? status,
    int? progress,
    List<Milestone>? milestones,
  }) async {
    final current = state ?? [];
    // Optimistik
    state = current.map((p) {
      if (p.id == id) {
        return p.copyWith(
          status: status,
          progress: progress,
          milestones: milestones,
        );
      }
      return p;
    }).toList();

    try {
      final updated = await PlanService.update(
        id,
        status: status,
        progress: progress,
        milestones: milestones,
      );
      if (mounted) {
        state = (state ?? []).map((p) => p.id == id ? updated : p).toList();
      }
    } catch (_) {
      await _load();
      rethrow;
    }
  }

  Future<void> toggleMilestone(String planId, String milestoneId) async {
    final plan = (state ?? []).firstWhere((p) => p.id == planId);
    final updated = plan.milestones.map((m) {
      if (m.id == milestoneId) return m.copyWith(isDone: !m.isDone);
      return m;
    }).toList();
    await updatePlan(planId, milestones: updated);
  }
}

final planNotifierProvider =
    StateNotifierProvider<PlanNotifier, List<PlanModel>?>(
  (_) => PlanNotifier(),
);
