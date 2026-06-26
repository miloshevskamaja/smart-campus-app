import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/class_schedule_model.dart';
import '../utils/constants.dart';

class ScheduleService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<ClassScheduleModel>> getSchedule({
    required String program,
    required int year,
  }) async {
    final snapshot = await _firestore
        .collection(AppConstants.scheduleCollection)
        .where('program', isEqualTo: program)
        .where('year', isEqualTo: year)
        .get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return ClassScheduleModel.fromJson(data);
    }).toList();
  }

  Future<List<ClassScheduleModel>> getScheduleForDay({
    required String program,
    required int year,
    required String day,
  }) async {
    final snapshot = await _firestore
        .collection(AppConstants.scheduleCollection)
        .where('program', isEqualTo: program)
        .where('year', isEqualTo: year)
        .where('dayOfWeek', isEqualTo: day)
        .orderBy('startTime')
        .get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return ClassScheduleModel.fromJson(data);
    }).toList();
  }

  // Seed demo data into Firestore (call once for development)
  Future<void> seedDemoSchedule() async {
    final batch = _firestore.batch();
    final col = _firestore.collection(AppConstants.scheduleCollection);

    final entries = [
      {
        'subject': 'Алгоритми и податочни структури',
        'professor': 'проф. д-р Иван Петров',
        'room': 'АМФ 1',
        'dayOfWeek': 'Понеделник',
        'startTime': '09:00',
        'endTime': '10:30',
        'program': 'Компјутерски науки',
        'year': 2,
        'type': 'lecture',
      },
      {
        'subject': 'Бази на податоци',
        'professor': 'доц. д-р Марија Ковач',
        'room': 'Лаб 3',
        'dayOfWeek': 'Понеделник',
        'startTime': '11:00',
        'endTime': '12:30',
        'program': 'Компјутерски науки',
        'year': 2,
        'type': 'lab',
      },
      {
        'subject': 'Оперативни системи',
        'professor': 'проф. д-р Стефан Николов',
        'room': 'АМФ 2',
        'dayOfWeek': 'Вторник',
        'startTime': '10:00',
        'endTime': '11:30',
        'program': 'Компјутерски науки',
        'year': 2,
        'type': 'lecture',
      },
      {
        'subject': 'Компјутерски мрежи',
        'professor': 'доц. д-р Ана Трајкова',
        'room': 'Лаб 1',
        'dayOfWeek': 'Среда',
        'startTime': '09:00',
        'endTime': '11:00',
        'program': 'Компјутерски науки',
        'year': 2,
        'type': 'lab',
      },
      {
        'subject': 'Алгоритми и податочни структури',
        'professor': 'проф. д-р Иван Петров',
        'room': 'Аудиториум А',
        'dayOfWeek': 'Четврток',
        'startTime': '13:00',
        'endTime': '14:30',
        'program': 'Компјутерски науки',
        'year': 2,
        'type': 'exercise',
      },
      {
        'subject': 'Математика 2',
        'professor': 'проф. д-р Елена Димитрова',
        'room': 'АМФ 1',
        'dayOfWeek': 'Петок',
        'startTime': '08:00',
        'endTime': '09:30',
        'program': 'Компјутерски науки',
        'year': 2,
        'type': 'lecture',
      },
    ];

    for (final entry in entries) {
      final ref = col.doc();
      batch.set(ref, entry);
    }
    await batch.commit();
  }
}
