import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/soft_card.dart';
import '../../home/presentation/home_providers.dart';

final nutritionProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, childId) async {
  final data = await ref.watch(apiClientProvider).get('/children/$childId/nutrition');
  return Map<String, dynamic>.from(data['plan'] as Map);
});

class NutritionScreen extends ConsumerWidget {
  const NutritionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(activeChildProvider).valueOrNull;
    if (child == null) {
      return const Scaffold(body: Center(child: Text('Add a child profile first')));
    }
    final async = ref.watch(nutritionProvider(child.id));
    return Scaffold(
      appBar: AppBar(title: const Text('Nutrition Plan')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('$e'))),
        data: (plan) {
          final meals = (plan['meals'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
          final focus = (plan['nutrientFocus'] as List? ?? []).cast<String>();
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              SoftCard(
                child: Row(
                  children: [
                    const Icon(Icons.restaurant_menu, color: AppColors.coral),
                    const SizedBox(width: 12),
                    Text(plan['ageBand'] as String? ?? '', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: focus
                    .map((n) => Chip(label: Text(n), backgroundColor: AppColors.lavenderBg))
                    .toList(),
              ),
              const SizedBox(height: 16),
              Text("Today’s Meal Plan", style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              ...meals.map((m) {
                final foods = (m['foods'] as List? ?? []).cast<String>().join(', ');
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SoftCard(
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppColors.coral.withValues(alpha: 0.2),
                          child: const Icon(Icons.ramen_dining_outlined, color: AppColors.coral),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text((m['slot'] as String).toUpperCase(), style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                              Text(m['title'] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
                              Text(foods, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),
              Text(plan['message'] as String? ?? '', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ],
          );
        },
      ),
    );
  }
}
