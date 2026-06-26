class ClassScheduleModel {
  final String id;
  final String subject;
  final String professor;
  final String room;
  final String dayOfWeek;
  final String startTime;
  final String endTime;
  final String program;
  final int year;
  final String type;

  ClassScheduleModel({
    required this.id,
    required this.subject,
    required this.professor,
    required this.room,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.program,
    required this.year,
    this.type = 'lecture',
  });

  factory ClassScheduleModel.fromJson(Map<String, dynamic> json) =>
      ClassScheduleModel(
        id: json['id'] as String,
        subject: json['subject'] as String,
        professor: json['professor'] as String,
        room: json['room'] as String,
        dayOfWeek: json['dayOfWeek'] as String,
        startTime: json['startTime'] as String,
        endTime: json['endTime'] as String,
        program: json['program'] as String,
        year: (json['year'] as num).toInt(),
        type: json['type'] as String? ?? 'lecture',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'subject': subject,
        'professor': professor,
        'room': room,
        'dayOfWeek': dayOfWeek,
        'startTime': startTime,
        'endTime': endTime,
        'program': program,
        'year': year,
        'type': type,
      };

  String get typeLabel {
    const labels = {
      'lecture': 'Предавање',
      'lab': 'Лабораторија',
      'exercise': 'Аудиториска вежба',
      'seminar': 'Семинар',
    };
    return labels[type] ?? type;
  }
}
