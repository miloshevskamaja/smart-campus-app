import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/consultation_model.dart';

class ConsultationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  static const _profCol = 'professors';
  static const _signupCol = 'consultation_signups';

  Future<List<ProfessorModel>> getProfessors() async {
    final snap = await _db.collection(_profCol).orderBy('name').get();
    return snap.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return ProfessorModel.fromJson(data);
    }).toList();
  }

  Future<Set<String>> getSignedUpSlots(String userId) async {
    final snap = await _db
        .collection(_signupCol)
        .where('studentId', isEqualTo: userId)
        .get();
    return snap.docs
        .map((doc) => doc.data()['slotId'] as String)
        .toSet();
  }

  Future<void> signUp({
    required String slotId,
    required String professorId,
    required String professorName,
    required String studentId,
    required String studentName,
    required String day,
    required String time,
    required String room,
  }) async {
    // Prevent duplicate signups
    final existing = await _db
        .collection(_signupCol)
        .where('slotId', isEqualTo: slotId)
        .where('studentId', isEqualTo: studentId)
        .get();
    if (existing.docs.isNotEmpty) {
      throw Exception('Веќе си пријавен за овој термин.');
    }

    final id = _uuid.v4();
    await _db.collection(_signupCol).doc(id).set(
          ConsultationSignup(
            id: id,
            slotId: slotId,
            professorId: professorId,
            professorName: professorName,
            studentId: studentId,
            studentName: studentName,
            day: day,
            time: time,
            room: room,
            createdAt: DateTime.now(),
          ).toJson(),
        );
  }

  Future<void> cancelSignup(String slotId, String studentId) async {
    final snap = await _db
        .collection(_signupCol)
        .where('slotId', isEqualTo: slotId)
        .where('studentId', isEqualTo: studentId)
        .get();
    for (final doc in snap.docs) {
      await doc.reference.delete();
    }
  }
}
