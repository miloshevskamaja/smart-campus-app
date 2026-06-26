import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/check_in_model.dart';
import '../utils/constants.dart';

class CheckInService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  Future<CheckInModel> checkIn({
    required String userId,
    required String qrData,
  }) async {
    late LectureQrModel lecture;
    try {
      final json = jsonDecode(qrData) as Map<String, dynamic>;
      lecture = LectureQrModel.fromJson(json);
    } catch (_) {
      throw Exception('Невалиден QR код.');
    }

    if (!lecture.isValid) {
      throw Exception('QR кодот е истечен.');
    }

    // Check for duplicate
    final existing = await _firestore
        .collection(AppConstants.checkInsCollection)
        .where('userId', isEqualTo: userId)
        .where('lectureId', isEqualTo: lecture.lectureId)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) {
      throw Exception('Веќе сте пријавени на ова предавање.');
    }

    final id = _uuid.v4();
    final checkIn = CheckInModel(
      id: id,
      userId: userId,
      lectureId: lecture.lectureId,
      subject: lecture.subject,
      professor: lecture.professor,
      timestamp: DateTime.now(),
    );
    await _firestore
        .collection(AppConstants.checkInsCollection)
        .doc(id)
        .set(checkIn.toJson());
    return checkIn;
  }

  Future<List<CheckInModel>> getUserCheckIns(String userId) async {
    final snapshot = await _firestore
        .collection(AppConstants.checkInsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return CheckInModel.fromJson(data);
    }).toList();
  }
}
