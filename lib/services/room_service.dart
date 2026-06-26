import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/room_model.dart';
import '../utils/constants.dart';

class RoomService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  Future<List<RoomModel>> getRooms() async {
    final snapshot = await _firestore
        .collection(AppConstants.roomsCollection)
        .orderBy('name')
        .get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return RoomModel.fromJson(data);
    }).toList();
  }

  Future<List<ReservationModel>> getReservationsForRoom({
    required String roomId,
    required DateTime date,
  }) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    // Query only by roomId to avoid requiring a composite Firestore index.
    // Date filtering is done client-side.
    final snapshot = await _firestore
        .collection(AppConstants.reservationsCollection)
        .where('roomId', isEqualTo: roomId)
        .get();
    return snapshot.docs
        .map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return ReservationModel.fromJson(data);
        })
        .where((r) =>
            !r.date.isBefore(startOfDay) && r.date.isBefore(endOfDay))
        .toList();
  }

  Future<List<ReservationModel>> getUserReservations(String userId) async {
    // orderBy on a different field than where() requires a composite index.
    // We sort client-side instead to avoid the index requirement.
    final snapshot = await _firestore
        .collection(AppConstants.reservationsCollection)
        .where('userId', isEqualTo: userId)
        .get();
    final list = snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return ReservationModel.fromJson(data);
    }).toList();
    list.sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  Future<ReservationModel> createReservation({
    required String roomId,
    required String roomName,
    required String userId,
    required String userName,
    required DateTime date,
    required String startTime,
    required String endTime,
    required String purpose,
  }) async {
    final id = _uuid.v4();
    final reservation = ReservationModel(
      id: id,
      roomId: roomId,
      roomName: roomName,
      userId: userId,
      userName: userName,
      date: date,
      startTime: startTime,
      endTime: endTime,
      purpose: purpose,
      createdAt: DateTime.now(),
    );
    await _firestore
        .collection(AppConstants.reservationsCollection)
        .doc(id)
        .set(reservation.toJson());
    return reservation;
  }

  Future<void> cancelReservation(String reservationId) async {
    await _firestore
        .collection(AppConstants.reservationsCollection)
        .doc(reservationId)
        .delete();
  }

  Future<void> seedDemoRooms() async {
    final col = _firestore.collection(AppConstants.roomsCollection);
    final batch = _firestore.batch();
    final rooms = [
      {'name': 'Амфитеатар 1', 'building': 'Главна зграда', 'capacity': 200, 'type': 'amphitheater', 'amenities': ['Проектор', 'Микрофон', 'Клима']},
      {'name': 'Амфитеатар 2', 'building': 'Главна зграда', 'capacity': 150, 'type': 'amphitheater', 'amenities': ['Проектор', 'Микрофон']},
      {'name': 'Лабораторија 1', 'building': 'Крило А', 'capacity': 30, 'type': 'lab', 'amenities': ['Компјутери', 'Проектор', 'Интернет']},
      {'name': 'Лабораторија 2', 'building': 'Крило А', 'capacity': 30, 'type': 'lab', 'amenities': ['Компјутери', 'Проектор']},
      {'name': 'Лабораторија 3', 'building': 'Крило Б', 'capacity': 24, 'type': 'lab', 'amenities': ['Компјутери', 'Мрежна опрема']},
      {'name': 'Аудиториум А', 'building': 'Крило А', 'capacity': 60, 'type': 'classroom', 'amenities': ['Проектор', 'Табла', 'Клима']},
      {'name': 'Аудиториум Б', 'building': 'Крило Б', 'capacity': 60, 'type': 'classroom', 'amenities': ['Проектор', 'Табла']},
      {'name': 'Семинарска соба 1', 'building': 'Главна зграда', 'capacity': 20, 'type': 'seminar', 'amenities': ['Проектор', 'Бела табла']},
      {'name': 'Семинарска соба 2', 'building': 'Крило А', 'capacity': 15, 'type': 'seminar', 'amenities': ['ТВ екран', 'Бела табла']},
    ];
    for (final room in rooms) {
      batch.set(col.doc(), room);
    }
    await batch.commit();
  }
}
