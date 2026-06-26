class ConsultationSlot {
  final String id;
  final String day;
  final String time;
  final String room;

  const ConsultationSlot({
    required this.id,
    required this.day,
    required this.time,
    required this.room,
  });

  factory ConsultationSlot.fromJson(Map<String, dynamic> json) => ConsultationSlot(
        id: json['id'] as String,
        day: json['day'] as String,
        time: json['time'] as String,
        room: json['room'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'day': day,
        'time': time,
        'room': room,
      };
}

class ProfessorModel {
  final String id;
  final String name;
  final String title;
  final String office;
  final String email;
  final List<ConsultationSlot> slots;

  const ProfessorModel({
    required this.id,
    required this.name,
    required this.title,
    required this.office,
    required this.email,
    required this.slots,
  });

  factory ProfessorModel.fromJson(Map<String, dynamic> json) => ProfessorModel(
        id: json['id'] as String,
        name: json['name'] as String,
        title: json['title'] as String? ?? '',
        office: json['office'] as String? ?? '',
        email: json['email'] as String? ?? '',
        slots: (json['slots'] as List? ?? [])
            .map((s) => ConsultationSlot.fromJson(s as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'title': title,
        'office': office,
        'email': email,
        'slots': slots.map((s) => s.toJson()).toList(),
      };
}

class ConsultationSignup {
  final String id;
  final String slotId;
  final String professorId;
  final String professorName;
  final String studentId;
  final String studentName;
  final String day;
  final String time;
  final String room;
  final DateTime createdAt;

  const ConsultationSignup({
    required this.id,
    required this.slotId,
    required this.professorId,
    required this.professorName,
    required this.studentId,
    required this.studentName,
    required this.day,
    required this.time,
    required this.room,
    required this.createdAt,
  });

  factory ConsultationSignup.fromJson(Map<String, dynamic> json) => ConsultationSignup(
        id: json['id'] as String,
        slotId: json['slotId'] as String,
        professorId: json['professorId'] as String,
        professorName: json['professorName'] as String,
        studentId: json['studentId'] as String,
        studentName: json['studentName'] as String,
        day: json['day'] as String,
        time: json['time'] as String,
        room: json['room'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'slotId': slotId,
        'professorId': professorId,
        'professorName': professorName,
        'studentId': studentId,
        'studentName': studentName,
        'day': day,
        'time': time,
        'room': room,
        'createdAt': createdAt.toIso8601String(),
      };
}
