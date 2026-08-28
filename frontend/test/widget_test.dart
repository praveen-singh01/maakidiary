import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maakidiary/core/theme/app_colors.dart';
import 'package:maakidiary/core/widgets/soft_card.dart';
import 'package:maakidiary/features/home/presentation/home_models.dart';

void main() {
  test('DailyPlan parses progress', () {
    final plan = DailyPlan.fromJson({
      'id': '1',
      'date': '2026-08-29',
      'tasks': [
        {
          'taskId': 't1',
          'category': 'brain',
          'title': 'Face & Voice Game',
          'subtitle': '5 mins',
          'status': 'done',
          'activityId': null,
        },
      ],
      'progress': {'done': 1, 'total': 1},
    });
    expect(plan.done, 1);
    expect(plan.tasks.first.isDone, isTrue);
  });

  testWidgets('SoftCard renders child', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SoftCard(child: Text('Hello Nest')),
        ),
      ),
    );
    expect(find.text('Hello Nest'), findsOneWidget);
  });

  test('category colors are defined', () {
    expect(AppColors.category('feeding'), AppColors.coral);
    expect(AppColors.category('brain'), AppColors.primary);
  });
}
