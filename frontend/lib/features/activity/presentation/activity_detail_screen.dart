import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/soft_card.dart';
import '../../home/presentation/home_providers.dart';

final activityProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, id) async {
  final api = ref.watch(apiClientProvider);
  final data = await api.get('/activities/$id');
  return Map<String, dynamic>.from(data['activity'] as Map);
});

class ActivityDetailScreen extends ConsumerWidget {
  const ActivityDetailScreen({
    super.key,
    required this.activityId,
    this.childId,
    this.taskId,
  });

  final String activityId;
  final String? childId;
  final String? taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(activityProvider(activityId));
    return Scaffold(
      appBar: AppBar(title: const Text('Activity')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (a) {
          final steps = (a['steps'] as List? ?? []).cast<String>();
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              SoftCard(
                color: AppColors.lavenderBg,
                child: Column(
                  children: [
                    const Icon(Icons.child_care, size: 72, color: AppColors.primary),
                    const SizedBox(height: 8),
                    Text('${a['durationMins']} mins', style: const TextStyle(color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(a['title'] as String, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              const Text('How to do it', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ...steps.asMap().entries.map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(radius: 12, backgroundColor: AppColors.primary, child: Text('${e.key + 1}', style: const TextStyle(fontSize: 12, color: Colors.white))),
                          const SizedBox(width: 10),
                          Expanded(child: Text(e.value)),
                        ],
                      ),
                    ),
                  ),
              const SizedBox(height: 12),
              SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Why it matters', style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(a['whyItMatters'] as String? ?? '', style: const TextStyle(color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  if (childId != null && taskId != null) {
                    await ref.read(apiClientProvider).post(
                      '/children/$childId/daily-plan/tasks/$taskId/complete',
                    );
                    ref.invalidate(dailyPlanProvider(childId!));
                  }
                  if (context.mounted) context.pop();
                },
                child: const Text('Mark as Done'),
              ),
            ],
          );
        },
      ),
    );
  }
}
