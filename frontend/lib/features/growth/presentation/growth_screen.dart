import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/soft_card.dart';
import '../../home/presentation/home_providers.dart';

final growthProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, childId) async {
  return ref.watch(apiClientProvider).get('/children/$childId/growth');
});

class GrowthScreen extends ConsumerStatefulWidget {
  const GrowthScreen({super.key});

  @override
  ConsumerState<GrowthScreen> createState() => _GrowthScreenState();
}

class _GrowthScreenState extends ConsumerState<GrowthScreen> {
  String _type = 'weight';

  @override
  Widget build(BuildContext context) {
    final child = ref.watch(activeChildProvider).valueOrNull;
    if (child == null) {
      return const Scaffold(body: Center(child: Text('Add a child profile first')));
    }
    final async = ref.watch(growthProvider(child.id));

    return Scaffold(
      appBar: AppBar(
        title: Text("${child.name}'s Growth"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _addMeasurement(context, child.id),
          ),
        ],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (data) {
          final latest = Map<String, dynamic>.from(data['latest'] as Map? ?? {});
          final measurements = (data['measurements'] as List? ?? [])
              .map((e) => Map<String, dynamic>.from(e as Map))
              .where((m) => m['type'] == _type)
              .toList();
          final refCurve = (data['reference']?['weightKgByMonth'] as List? ?? []).cast<num>();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'weight', label: Text('Weight')),
                  ButtonSegment(value: 'height', label: Text('Height')),
                  ButtonSegment(value: 'head', label: Text('Head')),
                ],
                selected: {_type},
                onSelectionChanged: (s) => setState(() => _type = s.first),
              ),
              const SizedBox(height: 16),
              SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      latest[_type] != null
                          ? '${latest[_type]['value']} ${latest[_type]['unit']}'
                          : 'No measurement yet',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(data['message'] as String? ?? '', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SoftCard(
                child: SizedBox(
                  height: 220,
                  child: LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: true, drawVerticalLine: false),
                      titlesData: const FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        if (_type == 'weight' && refCurve.isNotEmpty)
                          LineChartBarData(
                            spots: [
                              for (var i = 0; i < refCurve.length; i++)
                                FlSpot(i.toDouble(), refCurve[i].toDouble()),
                            ],
                            color: AppColors.mint.withValues(alpha: 0.5),
                            dotData: const FlDotData(show: false),
                          ),
                        LineChartBarData(
                          spots: [
                            for (var i = 0; i < measurements.length; i++)
                              FlSpot(i.toDouble(), (measurements[i]['value'] as num).toDouble()),
                          ],
                          color: AppColors.primary,
                          barWidth: 3,
                          isCurved: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Charts are illustrative. Discuss concerns with your pediatrician.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _addMeasurement(BuildContext context, String childId) async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add $_type'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(hintText: _type == 'weight' ? 'e.g. 6.4' : 'e.g. 63.2'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );
    if (ok != true) return;
    final value = double.tryParse(controller.text.trim());
    if (value == null) return;
    final unit = _type == 'weight' ? 'kg' : 'cm';
    await ref.read(apiClientProvider).post('/children/$childId/growth', data: {
      'type': _type,
      'value': value,
      'unit': unit,
      'measuredAt': DateTime.now().toIso8601String(),
    });
    ref.invalidate(growthProvider(childId));
  }
}
