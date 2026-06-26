class CheckInModel {
  final String id;
  final String userId;
  final String lectureId;
  final String subject;
  final String professor;
  final DateTime timestamp;

  CheckInModel({
    required this.id,
    required this.userId,
    required this.lectureId,
    required this.subject,
    required this.professor,
    required this.timestamp,
  });

  factory CheckInModel.fromJson(Map<String, dynamic> json) => CheckInModel(
        id: json['id'] as String,
        userId: json['userId'] as String,
        lectureId: json['lectureId'] as String,
        subject: json['subject'] as String,
        professor: json['professor'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'lectureId': lectureId,
        'subject': subject,
        'professor': professor,
        'timestamp': timestamp.toIso8601String(),
      };
}

class LectureQrModel {
  final String lectureId;
  final String subject;
  final String professor;
  final String room;
  final DateTime validUntil;

  LectureQrModel({
    required this.lectureId,
    required this.subject,
    required this.professor,
    required this.room,
    required this.validUntil,
  });

  factory LectureQrModel.fromJson(Map<String, dynamic> json) => LectureQrModel(
        lectureId: json['lectureId'] as String,
        subject: json['subject'] as String,
        professor: json['professor'] as String,
        room: json['room'] as String,
        validUntil: DateTime.parse(json['validUntil'] as String),
      );

  bool get isValid => DateTime.now().isBefore(validUntil);
}
