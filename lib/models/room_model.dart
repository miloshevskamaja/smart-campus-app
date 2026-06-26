class RoomModel {
  final String id;
  final String name;
  final String building;
  final int capacity;
  final String type;
  final List<String> amenities;

  RoomModel({
    required this.id,
    required this.name,
    required this.building,
    required this.capacity,
    required this.type,
    this.amenities = const [],
  });

  factory RoomModel.fromJson(Map<String, dynamic> json) => RoomModel(
        id: json['id'] as String,
        name: json['name'] as String,
        building: json['building'] as String,
        capacity: (json['capacity'] as num).toInt(),
        type: json['type'] as String,
        amenities: List<String>.from(json['amenities'] as List? ?? []),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'building': building,
        'capacity': capacity,
        'type': type,
        'amenities': amenities,
      };

  String get typeLabel {
    const labels = {
      'classroom': 'Училница',
      'lab': 'Лабораторија',
      'amphitheater': 'Амфитеатар',
      'seminar': 'Семинарска соба',
    };
    return labels[type] ?? type;
  }
}

class ReservationModel {
  final String id;
  final String roomId;
  final String roomName;
  final String userId;
  final String userName;
  final DateTime date;
  final String startTime;
  final String endTime;
  final String purpose;
  final DateTime createdAt;

  ReservationModel({
    required this.id,
    required this.roomId,
    required this.roomName,
    required this.userId,
    required this.userName,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.purpose,
    required this.createdAt,
  });

  factory ReservationModel.fromJson(Map<String, dynamic> json) =>
      ReservationModel(
        id: json['id'] as String,
        roomId: json['roomId'] as String,
        roomName: json['roomName'] as String,
        userId: json['userId'] as String,
        userName: json['userName'] as String,
        date: DateTime.parse(json['date'] as String),
        startTime: json['startTime'] as String,
        endTime: json['endTime'] as String,
        purpose: json['purpose'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'roomId': roomId,
        'roomName': roomName,
        'userId': userId,
        'userName': userName,
        'date': date.toIso8601String(),
        'startTime': startTime,
        'endTime': endTime,
        'purpose': purpose,
        'createdAt': createdAt.toIso8601String(),
      };
}
