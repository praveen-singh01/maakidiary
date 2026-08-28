import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/soft_card.dart';
import '../../home/presentation/home_providers.dart';

final milestonesProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, childId) async {
  return ref.watch(apiClientProvider).get('/children/$childId/milestones');
});

class MilestonesScreen extends ConsumerWidget {
  const MilestonesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(activeChildProvider).valueOrNull;
    if (child == null) {
      return const Scaffold(body: Center(child: Text('Add a child profile first')));
    }
    final async = ref.watch(milestonesProvider(child.id));
    return Scaffold(
      appBar: AppBar(title: const Text('Milestones')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (data) {
          final items = (data['milestones'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('Around ${data['ageWeeks']} weeks', style: const TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 12),
              ...items.map((m) {
                final achieved = m['achieved'] == true;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SoftCard(
                    onTap: achieved
                        ? null
                        : () async {
                            await ref.read(apiClientProvider).post(
                              '/children/${child.id}/milestones/${m['id']}/achieve',
                            );
                            ref.invalidate(milestonesProvider(child.id));
                          },
                    child: Row(
                      children: [
                        Icon(achieved ? Icons.check_box : Icons.check_box_outline_blank, color: AppColors.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(m['title'] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
                              Text('${m['area']} · ${m['description']}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
