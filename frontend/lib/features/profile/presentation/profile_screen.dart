import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/soft_card.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../home/presentation/home_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(activeChildProvider).valueOrNull;
    final user = ref.watch(authControllerProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SoftCard(
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.lavenderBg,
                  child: Icon(Icons.child_care, color: AppColors.primary, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(child?.name ?? 'No child yet', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                      Text(child == null ? 'Create a profile to personalize' : '${child.ageLabel} · Birth ${child.birthWeightKg} kg',
                          style: const TextStyle(color: AppColors.textSecondary)),
                      Text(user?.email ?? '', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _MenuTile(icon: Icons.person_outline, title: 'Child Profile', onTap: () => context.push('/onboarding')),
          _MenuTile(icon: Icons.restaurant_outlined, title: 'Nutrition Plan', onTap: () => context.push('/nutrition')),
          _MenuTile(icon: Icons.vaccines_outlined, title: 'Vaccination', onTap: () => context.push('/vaccines')),
          _MenuTile(icon: Icons.flag_outlined, title: 'Milestones', onTap: () => context.push('/milestones')),
          _MenuTile(icon: Icons.workspace_premium_outlined, title: 'Premium', onTap: () => context.push('/paywall')),
          _MenuTile(
            icon: Icons.logout,
            title: 'Sign out',
            onTap: () async {
              await ref.read(authControllerProvider.notifier).signOut();
              if (context.mounted) context.go('/sign-in');
            },
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.icon, required this.title, required this.onTap});
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SoftCard(
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600))),
            const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
