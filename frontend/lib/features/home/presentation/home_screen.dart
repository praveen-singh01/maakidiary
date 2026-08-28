import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/soft_card.dart';
import '../../auth/presentation/auth_providers.dart';
import 'home_models.dart';
import 'home_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider).valueOrNull;
    final childAsync = ref.watch(activeChildProvider);

    return childAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (child) {
        if (child == null) {
          return Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => context.go('/onboarding'),
                child: const Text('Create child profile'),
              ),
            ),
          );
        }
        final planAsync = ref.watch(dailyPlanProvider(child.id));
        return Scaffold(
          body: SafeArea(
            child: planAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => AsyncBody(isLoading: false, error: e, isEmpty: false, onRetry: () => ref.invalidate(dailyPlanProvider(child.id)), child: const SizedBox()),
              data: (plan) => _HomeBody(
                parentName: auth?.displayName ?? 'Parent',
                child: child,
                plan: plan,
                onComplete: (task) async {
                  await ref.read(apiClientProvider).post(
                    '/children/${child.id}/daily-plan/tasks/${task.taskId}/complete',
                  );
                  ref.invalidate(dailyPlanProvider(child.id));
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody({
    required this.parentName,
    required this.child,
    required this.plan,
    required this.onComplete,
  });

  final String parentName;
  final ChildProfile child;
  final DailyPlan plan;
  final Future<void> Function(DailyTask task) onComplete;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
      children: [
        Text('Good morning, $parentName ❤️', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text('${child.name} is ${child.ageLabel} old.', style: const TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 16),
        SizedBox(
          height: 72,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 7,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final day = today.subtract(Duration(days: 3 - i));
              final selected = DateFormat('yyyy-MM-dd').format(day) == plan.date;
              return Container(
                width: 52,
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      DateFormat('E').format(day).substring(0, 1),
                      style: TextStyle(color: selected ? Colors.white70 : AppColors.textSecondary, fontSize: 12),
                    ),
                    Text(
                      '${day.day}',
                      style: TextStyle(
                        color: selected ? Colors.white : AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        Text("Today’s 6", style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        const Text('Aaj bas ye cheezein karo.', style: TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 14),
        ...plan.tasks.map((task) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SoftCard(
              onTap: () {
                if (task.activityId != null) {
                  context.push('/activity/${task.activityId}?childId=${child.id}&taskId=${task.taskId}');
                }
              },
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.category(task.category).withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(_iconFor(task.category), color: AppColors.category(task.category)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(task.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text(task.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: task.isDone ? null : () => onComplete(task),
                    icon: Icon(
                      task.isDone ? Icons.check_circle : Icons.circle_outlined,
                      color: task.isDone ? AppColors.success : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 8),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Today’s progress: ${plan.done}/${plan.total}', style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: plan.total == 0 ? 0 : plan.done / plan.total,
                  minHeight: 10,
                  backgroundColor: AppColors.lavenderBg,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  IconData _iconFor(String category) {
    switch (category) {
      case 'feeding':
        return Icons.restaurant;
      case 'brain':
        return Icons.psychology_alt;
      case 'play':
        return Icons.toys_outlined;
      case 'sleep':
        return Icons.bedtime_outlined;
      case 'health':
        return Icons.health_and_safety_outlined;
      case 'bonding':
        return Icons.favorite_outline;
      default:
        return Icons.check;
    }
  }
}
