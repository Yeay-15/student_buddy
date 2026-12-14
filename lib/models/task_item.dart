import '../l10n/app_strings.dart';
import '../utils/formatters.dart';

enum TaskPriority { high, medium, low }

extension TaskPriorityX on TaskPriority {
  String get label {
    switch (this) {
      case TaskPriority.high:
        return S.t('priority.high');
      case TaskPriority.medium:
        return S.t('priority.medium');
      case TaskPriority.low:
        return S.t('priority.low');
    }
  }
}

enum TaskStatus { notStarted, inProgress, completed }

extension TaskStatusX on TaskStatus {
  String get label {
    switch (this) {
      case TaskStatus.notStarted:
        return S.t('status.notStarted');
      case TaskStatus.inProgress:
        return S.t('status.inProgress');
      case TaskStatus.completed:
        return S.t('status.completed');
    }
  }
}

class TaskItem {
  final String id;
  final String title;
  final String course;

  /// Id mata kuliah semester (ScheduleCourse.id) bila tugas terhubung ke
  /// jadwal kuliah; null untuk mata kuliah yang diketik bebas.
  final String? courseId;
  final TaskPriority priority;
  final DateTime dueDate;
  final int estimatedMinutes;
  final TaskStatus status;
  final DateTime? completedAt;

  const TaskItem({
    required this.id,
    required this.title,
    required this.course,
    this.courseId,
    required this.priority,
    required this.dueDate,
    required this.estimatedMinutes,
    this.status = TaskStatus.notStarted,
    this.completedAt,
  });

  bool get isCompleted => status == TaskStatus.completed;

  /// "2h 30m"
  String get durationLabel => formatDuration(estimatedMinutes);

  /// "5/14/2025"
  String get dueDateLabel => formatShortDate(dueDate);

  /// "Due tomorrow"
  String get dueLabel => formatDueLabel(dueDate);

  TaskItem copyWith({
    String? title,
    String? course,
    String? courseId,
    bool clearCourseId = false,
    TaskPriority? priority,
    DateTime? dueDate,
    int? estimatedMinutes,
    TaskStatus? status,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return TaskItem(
      id: id,
      title: title ?? this.title,
      course: course ?? this.course,
      courseId: clearCourseId ? null : (courseId ?? this.courseId),
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      status: status ?? this.status,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'course': course,
        if (courseId != null) 'courseId': courseId,
        'priority': priority.name,
        'dueDate': dueDate.toIso8601String(),
        'estimatedMinutes': estimatedMinutes,
        'status': status.name,
        'completedAt': completedAt?.toIso8601String(),
      };

  factory TaskItem.fromJson(Map<String, dynamic> json) => TaskItem(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        course: json['course'] as String? ?? '',
        courseId: json['courseId'] as String?,
        priority: TaskPriority.values.firstWhere(
          (p) => p.name == json['priority'],
          orElse: () => TaskPriority.medium,
        ),
        dueDate:
            DateTime.tryParse(json['dueDate'] as String? ?? '') ?? DateTime.now(),
        estimatedMinutes: (json['estimatedMinutes'] as num?)?.toInt() ?? 30,
        status: TaskStatus.values.firstWhere(
          (s) => s.name == json['status'],
          orElse: () => TaskStatus.notStarted,
        ),
        completedAt: json['completedAt'] == null
            ? null
            : DateTime.tryParse(json['completedAt'] as String),
      );
}