class AppConstants {
  static const String appName = 'Smart Campus';
  static const String appSubtitle = 'ФИНКИ Студентска Апликација';

  static const List<String> programs = [
    'Компјутерски науки',
    'Компјутерско инженерство',
    'Информатика',
    'Софтверско инженерство',
    'Комуникациски мрежи',
  ];

  static const List<int> years = [1, 2, 3, 4];

  static const List<String> daysOfWeek = [
    'Понеделник',
    'Вторник',
    'Среда',
    'Четврток',
    'Петок',
  ];

  static const Map<String, String> roomTypes = {
    'classroom': 'Училница',
    'lab': 'Лабораторија',
    'amphitheater': 'Амфитеатар',
    'seminar': 'Семинарска соба',
  };

  static const Map<String, String> classTypes = {
    'lecture': 'Предавање',
    'lab': 'Лабораториска вежба',
    'exercise': 'Аудиториска вежба',
    'seminar': 'Семинар',
  };

  // Firestore collection names
  static const String usersCollection = 'users';
  static const String eventsCollection = 'events';
  static const String scheduleCollection = 'schedule';
  static const String roomsCollection = 'rooms';
  static const String reservationsCollection = 'reservations';
  static const String checkInsCollection = 'check_ins';
  static const String lecturesCollection = 'lectures';
  static const String professorsCollection = 'professors';
  static const String consultationSignupsCollection = 'consultation_signups';

  // FINKI campus map coordinates (Скопје, Гази Баба)
  static const double campusLat = 42.00465;
  static const double campusLng = 21.40903;

  static const Map<String, Map<String, double>> campusPoints = {
    'ФИНКИ — Главна':      {'lat': 42.00465, 'lng': 21.40903},
    'Амфитеатар 1':        {'lat': 42.00418, 'lng': 21.40848},
    'Амфитеатар 2':        {'lat': 42.00455, 'lng': 21.40892},
    'Лабораторија А':      {'lat': 42.00408, 'lng': 21.40905},
    'Лабораторија Б':      {'lat': 42.00462, 'lng': 21.40838},
    'Студентска служба':   {'lat': 42.00432, 'lng': 21.40915},
    'Библиотека':          {'lat': 42.00458, 'lng': 21.40858},
    'Кафетерија':          {'lat': 42.00424, 'lng': 21.40843},
    'Деканат':             {'lat': 42.00470, 'lng': 21.40910},
  };
}
