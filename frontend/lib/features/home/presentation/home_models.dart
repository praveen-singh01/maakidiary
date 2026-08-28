class ChildProfile {
  const ChildProfile({
    required this.id,
    required this.name,
    required this.dob,
    required this.gender,
    required this.birthWeightKg,
    required this.ageLabel,
    required this.ageMonths,
    required this.ageWeeks,
  });

  final String id;
  final String name;
  final String dob;
  final String gender;
  final double birthWeightKg;
  final String ageLabel;
  final int ageMonths;
  final int ageWeeks;

  factory ChildProfile.fromJson(Map<String, dynamic> json) => ChildProfile(
        id: json['id'] as String,
        name: json['name'] as String,
        dob: json['dob'] as String,
        gender: json['gender'] as String,
        birthWeightKg: (json['birthWeightKg'] as num).toDouble(),
        ageLabel: (json['ageLabel'] as String?) ?? '',
        ageMonths: (json['ageMonths'] as num?)?.toInt() ?? 0,
        ageWeeks: (json['ageWeeks'] as num?)?.toInt() ?? 0,
      );
}

class DailyTask {
  const DailyTask({
    required this.taskId,
    required this.category,
    required this.title,
    required this.subtitle,
    required this.status,
    this.activityId,
  });

  final String taskId;
  final String category;
  final String title;
  final String subtitle;
  final String status;
  final String? activityId;

  bool get isDone => status == 'done';

  factory DailyTask.fromJson(Map<String, dynamic> json) => DailyTask(
        taskId: json['taskId'] as String,
        category: json['category'] as String,
        title: json['title'] as String,
        subtitle: (json['subtitle'] as String?) ?? '',
        status: json['status'] as String,
        activityId: json['activityId'] as String?,
      );
}

class DailyPlan {
  const DailyPlan({
    required this.id,
    required this.date,
    required this.tasks,
    required this.done,
    required this.total,
  });

  final String id;
  final String date;
  final List<DailyTask> tasks;
  final int done;
  final int total;

  factory DailyPlan.fromJson(Map<String, dynamic> json) {
    final progress = json['progress'] as Map<String, dynamic>? ?? {};
    return DailyPlan(
      id: json['id'] as String,
      date: json['date'] as String,
      tasks: (json['tasks'] as List)
          .map((e) => DailyTask.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      done: (progress['done'] as num?)?.toInt() ?? 0,
      total: (progress['total'] as num?)?.toInt() ?? 0,
    );
  }
}
