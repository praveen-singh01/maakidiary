import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/soft_card.dart';
import '../../home/presentation/home_providers.dart';

final vaccinesProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, childId) async {
  return ref.watch(apiClientProvider).get('/children/$childId/vaccines');
});

class VaccinationScreen extends ConsumerWidget {
  const VaccinationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(activeChildProvider).valueOrNull;
    if (child == null) {
      return const Scaffold(body: Center(child: Text('Add a child profile first')));
    }
    final async = ref.watch(vaccinesProvider(child.id));
    return Scaffold(
      appBar: AppBar(title: const Text('Vaccination')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (data) {
          final upcoming = (data['upcoming'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
          final completed = (data['completed'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('Upcoming', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              ...upcoming.map((v) => _VaccineTile(
                    vaccine: v,
                    trailing: IconButton(
                      icon: const Icon(Icons.check_circle_outline, color: AppColors.mint),
                      onPressed: () async {
                        await ref.read(apiClientProvider).patch(
                          '/children/${child.id}/vaccines/${v['code']}',
                          data: {'status': 'completed'},
                        );
                        ref.invalidate(vaccinesProvider(child.id));
                      },
                    ),
                  )),
              const SizedBox(height: 20),
              Text('Completed', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              ...completed.map((v) => _VaccineTile(
                    vaccine: v,
                    trailing: const Icon(Icons.check_circle, color: AppColors.success),
                  )),
              const SizedBox(height: 16),
              Text(data['disclaimer'] as String? ?? '', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ],
          );
        },
      ),
    );
  }
}

class _VaccineTile extends StatelessWidget {
  const _VaccineTile({required this.vaccine, required this.trailing});
  final Map<String, dynamic> vaccine;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SoftCard(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(vaccine['name'] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(
                    vaccine['status'] == 'completed'
                        ? 'Completed ${vaccine['completedAt']}'
                        : 'Due ${vaccine['dueAt']}',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}
