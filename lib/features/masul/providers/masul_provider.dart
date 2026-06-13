import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/masul_model.dart';
import '../services/masul_service.dart';

final masulProfileProvider = FutureProvider<MasulProfile>((ref) async {
  return MasulService.getProfile();
});

final masulStatsProvider = FutureProvider<MasulStats>((ref) async {
  return MasulService.getStats();
});
