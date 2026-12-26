enum EducationKind { lesson, exam, homework, note }

class EducationEntry {
  const EducationEntry({
    required this.id,
    required this.kind,
    required this.subject,
    required this.title,
    required this.date,
    this.isCompleted = false,
  });

  final String id;
  final EducationKind kind;
  final String subject;
  final String title;
  final DateTime date;
  final bool isCompleted;

  EducationEntry copyWith(
          {String? subject,
          String? title,
          DateTime? date,
          bool? isCompleted}) =>
      EducationEntry(
        id: id,
        kind: kind,
        subject: subject ?? this.subject,
        title: title ?? this.title,
        date: date ?? this.date,
        isCompleted: isCompleted ?? this.isCompleted,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'kind': kind.name,
        'subject': subject,
        'title': title,
        'date': date.toIso8601String(),
        'isCompleted': isCompleted,
      };

  factory EducationEntry.fromJson(Map<String, Object?> json) => EducationEntry(
        id: json['id'] as String,
        kind: EducationKind.values.firstWhere(
            (item) => item.name == json['kind'],
            orElse: () => EducationKind.note),
        subject: json['subject'] as String,
        title: json['title'] as String,
        date: DateTime.parse(json['date'] as String),
        isCompleted: json['isCompleted'] as bool? ?? false,
      );
}
