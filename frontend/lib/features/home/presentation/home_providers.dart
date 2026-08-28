import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import 'home_models.dart';

final childrenProvider = FutureProvider<List<ChildProfile>>((ref) async {
  final api = ref.watch(apiClientProvider);
  final data = await api.get('/children');
  final list = data['children'] as List? ?? [];
  return list.map((e) => ChildProfile.fromJson(Map<String, dynamic>.from(e as Map))).toList();
});

final activeChildIdProvider = StateProvider<String?>((ref) => null);

final activeChildProvider = Provider<AsyncValue<ChildProfile?>>((ref) {
  final children = ref.watch(childrenProvider);
  final id = ref.watch(activeChildIdProvider);
  return children.whenData((list) {
    if (list.isEmpty) return null;
    if (id == null) return list.first;
    return list.firstWhere((c) => c.id == id, orElse: () => list.first);
  });
});

final dailyPlanProvider = FutureProvider.family<DailyPlan, String>((ref, childId) async {
  final api = ref.watch(apiClientProvider);
  final data = await api.get('/children/$childId/daily-plan');
  return DailyPlan.fromJson(Map<String, dynamic>.from(data['plan'] as Map));
});
