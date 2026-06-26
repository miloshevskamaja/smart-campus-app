import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event_model.dart';
import '../utils/constants.dart';

class EventService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<EventModel>> getEvents() async {
    final snapshot = await _firestore
        .collection(AppConstants.eventsCollection)
        .orderBy('date', descending: false)
        .get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return EventModel.fromJson(data);
    }).toList();
  }

  Stream<List<EventModel>> eventsStream() {
    return _firestore
        .collection(AppConstants.eventsCollection)
        .orderBy('date', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              data['id'] = doc.id;
              return EventModel.fromJson(data);
            }).toList());
  }

  Future<void> seedDemoEvents() async {
    final col = _firestore.collection(AppConstants.eventsCollection);
    final batch = _firestore.batch();
    final now = DateTime.now();

    final events = [
      {
        'title': 'ФИНКИ Open Day 2026',
        'description': 'Отворен ден за идни студенти. Презентации на студиски програми, лабораториски демо и можности за стипендии.',
        'date': now.add(const Duration(days: 7)).toIso8601String(),
        'location': 'Главна зграда ФИНКИ, Амфитеатар 1',
        'category': 'academic',
        'isPinned': true,
        'imageUrl': null,
      },
      {
        'title': 'Хакатон: AI Solutions 2026',
        'description': '48-часовен хакатон насочен кон решенија со вештачка интелигенција. Формирај тим и освои награди!',
        'date': now.add(const Duration(days: 14)).toIso8601String(),
        'location': 'Лабораторија Б, ФИНКИ',
        'category': 'competition',
        'isPinned': true,
        'imageUrl': null,
      },
      {
        'title': 'Гостин предавач: Cloud Computing',
        'description': 'Предавање на тема "Модерни Cloud архитектури и DevOps практики" со гостин предавач од индустријата.',
        'date': now.add(const Duration(days: 3)).toIso8601String(),
        'location': 'Амфитеатар 2',
        'category': 'lecture',
        'isPinned': false,
        'imageUrl': null,
      },
      {
        'title': 'Запишување предмети - Летен семестар',
        'description': 'Рок за пријавување предмети за летниот семестар 2025/26. Пријавувањето се врши преку iKnow системот.',
        'date': now.add(const Duration(days: 5)).toIso8601String(),
        'location': 'Студентска служба / iKnow',
        'category': 'administrative',
        'isPinned': false,
        'imageUrl': null,
      },
      {
        'title': 'Студентска конференција CIIT',
        'description': 'Годишна студентска конференција за ИТ иновации. Прими апстракти до 15 јуни.',
        'date': now.add(const Duration(days: 21)).toIso8601String(),
        'location': 'ФИНКИ - Конференциска сала',
        'category': 'conference',
        'isPinned': false,
        'imageUrl': null,
      },
    ];

    for (final event in events) {
      batch.set(col.doc(), event);
    }
    await batch.commit();
  }
}
