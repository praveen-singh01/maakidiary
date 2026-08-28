import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/soft_card.dart';

final contentProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.watch(apiClientProvider).get('/content');
});

class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(contentProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (data) {
          final categories = (data['categories'] as List? ?? []).cast<String>();
          final recommended = (data['recommended'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
          final courses = (data['courses'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextField(
                decoration: InputDecoration(
                  hintText: 'Search guidance…',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
                ),
                onSubmitted: (q) => ref.invalidate(contentProvider),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 88,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, i) => SoftCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.category_outlined, color: AppColors.primary),
                        const SizedBox(height: 6),
                        Text(categories[i], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text('Recommended for You', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              ...recommended.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SoftCard(
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(backgroundColor: AppColors.lavenderBg, child: Icon(item['type'] == 'video' ? Icons.play_arrow : Icons.article_outlined, color: AppColors.primary)),
                        title: Text(item['title'] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(item['summary'] as String? ?? ''),
                      ),
                    ),
                  )),
              const SizedBox(height: 12),
              Text('Top Courses', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              ...courses.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SoftCard(
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(item['title'] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(item['summary'] as String? ?? ''),
                        trailing: item['premium'] == true ? const Chip(label: Text('Premium')) : null,
                      ),
                    ),
                  )),
            ],
          );
        },
      ),
    );
  }
}
