import 'package:cloud_firestore/cloud_firestore.dart';

class SeedService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> seedAll() async {
    await Future.wait([
      _seedRooms(),
      _seedSchedule(),
      _seedEvents(),
      _seedProfessors(),
    ]);
  }

  Future<bool> isSeeded() async {
    final results = await Future.wait([
      _db.collection('rooms').limit(1).get(),
      _db.collection('professors').limit(1).get(),
    ]);
    return results.every((snap) => snap.docs.isNotEmpty);
  }

  // ─────────────────────────── ROOMS ───────────────────────────

  Future<void> _seedRooms() async {
    final rooms = [
      {
        'id': 'amp1',
        'name': 'Амфитеатар 1',
        'building': 'Главна зграда',
        'capacity': 200,
        'type': 'amphitheater',
        'amenities': ['проектор', 'микрофон', 'клима', 'видео надзор'],
      },
      {
        'id': 'amp2',
        'name': 'Амфитеатар 2',
        'building': 'Главна зграда',
        'capacity': 120,
        'type': 'amphitheater',
        'amenities': ['проектор', 'микрофон', 'клима'],
      },
      {
        'id': 'lab1',
        'name': 'Лабораторија 1',
        'building': 'Зграда Б',
        'capacity': 30,
        'type': 'lab',
        'amenities': ['компјутери', 'проектор', 'брз интернет', 'клима'],
      },
      {
        'id': 'lab2',
        'name': 'Лабораторија 2',
        'building': 'Зграда Б',
        'capacity': 30,
        'type': 'lab',
        'amenities': ['компјутери', 'проектор', 'брз интернет'],
      },
      {
        'id': 'lab3',
        'name': 'Лабораторија 3',
        'building': 'Зграда Б',
        'capacity': 25,
        'type': 'lab',
        'amenities': ['компјутери', 'клима', 'табла'],
      },
      {
        'id': 'lab4',
        'name': 'Лабораторија 4',
        'building': 'Зграда В',
        'capacity': 20,
        'type': 'lab',
        'amenities': ['компјутери', 'проектор', 'табла', 'клима'],
      },
      {
        'id': 'uc101',
        'name': 'Училница 101',
        'building': 'Главна зграда',
        'capacity': 45,
        'type': 'classroom',
        'amenities': ['проектор', 'табла', 'клима'],
      },
      {
        'id': 'uc102',
        'name': 'Училница 102',
        'building': 'Главна зграда',
        'capacity': 40,
        'type': 'classroom',
        'amenities': ['проектор', 'бела табла'],
      },
      {
        'id': 'uc103',
        'name': 'Училница 103',
        'building': 'Зграда В',
        'capacity': 35,
        'type': 'classroom',
        'amenities': ['проектор', 'клима'],
      },
      {
        'id': 'sem1',
        'name': 'Семинарска соба 1',
        'building': 'Главна зграда',
        'capacity': 20,
        'type': 'seminar',
        'amenities': ['ТВ екран', 'бела табла', 'клима'],
      },
      {
        'id': 'sem2',
        'name': 'Семинарска соба 2',
        'building': 'Зграда Б',
        'capacity': 15,
        'type': 'seminar',
        'amenities': ['проектор', 'бела табла'],
      },
    ];

    final batch = _db.batch();
    for (final r in rooms) {
      final ref = _db.collection('rooms').doc(r['id'] as String);
      batch.set(ref, r);
    }
    await batch.commit();
  }

  // ─────────────────────────── SCHEDULE ───────────────────────────

  Future<void> _seedSchedule() async {
    final entries = [
      // ── Компјутерски науки, година 2 ──
      _s('sch_kn2_1', 'Алгоритми и податочни структури', 'проф. д-р Иван Петровски',
          'uc101', 'Понеделник', '08:00', '10:00', 'Компјутерски науки', 2, 'lecture'),
      _s('sch_kn2_2', 'Алгоритми - вежби', 'асист. Мартин Јовановски',
          'lab1', 'Понеделник', '10:00', '12:00', 'Компјутерски науки', 2, 'exercise'),
      _s('sch_kn2_3', 'Оперативни системи', 'проф. д-р Ана Стефановска',
          'amp1', 'Вторник', '08:00', '10:00', 'Компјутерски науки', 2, 'lecture'),
      _s('sch_kn2_4', 'Оперативни системи - лаб', 'асист. Петар Димитровски',
          'lab2', 'Вторник', '12:00', '14:00', 'Компјутерски науки', 2, 'lab'),
      _s('sch_kn2_5', 'Бази на податоци', 'проф. д-р Владимир Трајковски',
          'uc102', 'Среда', '10:00', '12:00', 'Компјутерски науки', 2, 'lecture'),
      _s('sch_kn2_6', 'Бази на податоци - лаб', 'асист. Симона Петровска',
          'lab3', 'Среда', '12:00', '14:00', 'Компјутерски науки', 2, 'lab'),
      _s('sch_kn2_7', 'Дискретна математика', 'проф. д-р Сања Николовска',
          'amp2', 'Четврток', '08:00', '10:00', 'Компјутерски науки', 2, 'lecture'),
      _s('sch_kn2_8', 'Веб програмирање', 'проф. д-р Горан Спасовски',
          'lab3', 'Петок', '10:00', '12:00', 'Компјутерски науки', 2, 'lecture'),

      // ── Компјутерски науки, година 3 ──
      _s('sch_kn3_1', 'Вештачка интелигенција', 'проф. д-р Марија Велевска',
          'amp1', 'Понеделник', '10:00', '12:00', 'Компјутерски науки', 3, 'lecture'),
      _s('sch_kn3_2', 'Компјутерски мрежи', 'проф. д-р Никола Стојановски',
          'uc101', 'Вторник', '08:00', '10:00', 'Компјутерски науки', 3, 'lecture'),
      _s('sch_kn3_3', 'Компјутерски мрежи - лаб', 'асист. Тома Петровски',
          'lab4', 'Вторник', '10:00', '12:00', 'Компјутерски науки', 3, 'lab'),
      _s('sch_kn3_4', 'Машинско учење', 'проф. д-р Елена Поповска',
          'lab1', 'Среда', '12:00', '14:00', 'Компјутерски науки', 3, 'lab'),
      _s('sch_kn3_5', 'Распределени системи', 'проф. д-р Александар Ристовски',
          'uc102', 'Четврток', '10:00', '12:00', 'Компјутерски науки', 3, 'lecture'),
      _s('sch_kn3_6', 'Безбедност на системи', 'проф. д-р Тања Грујовска',
          'sem1', 'Петок', '08:00', '10:00', 'Компјутерски науки', 3, 'lecture'),

      // ── Компјутерски науки, година 4 ──
      _s('sch_kn4_1', 'Напредни алгоритми', 'проф. д-р Иван Петровски',
          'uc103', 'Понеделник', '12:00', '14:00', 'Компјутерски науки', 4, 'lecture'),
      _s('sch_kn4_2', 'Компјутерска графика', 'проф. д-р Борис Мицевски',
          'lab2', 'Среда', '08:00', '10:00', 'Компјутерски науки', 4, 'lab'),
      _s('sch_kn4_3', 'Дипломски семинар', 'проф. д-р Марија Велевска',
          'sem2', 'Четврток', '14:00', '16:00', 'Компјутерски науки', 4, 'seminar'),

      // ── Софтверско инженерство, година 2 ──
      _s('sch_si2_1', 'Инженерство на барања', 'проф. д-р Кристина Богданова',
          'uc101', 'Понеделник', '12:00', '14:00', 'Софтверско инженерство', 2, 'lecture'),
      _s('sch_si2_2', 'Тестирање на софтвер', 'проф. д-р Стефан Велјановски',
          'lab4', 'Вторник', '10:00', '12:00', 'Софтверско инженерство', 2, 'lab'),
      _s('sch_si2_3', 'Дизајн патерни', 'проф. д-р Лидија Трпевска',
          'amp2', 'Среда', '08:00', '10:00', 'Софтверско инженерство', 2, 'lecture'),
      _s('sch_si2_4', 'Агилни методологии', 'проф. д-р Борис Мицевски',
          'sem2', 'Четврток', '12:00', '14:00', 'Софтверско инженерство', 2, 'seminar'),
      _s('sch_si2_5', 'DevOps практики', 'проф. д-р Невена Стојкова',
          'lab2', 'Петок', '10:00', '12:00', 'Софтверско инженерство', 2, 'lab'),

      // ── Информатика, година 1 ──
      _s('sch_inf1_1', 'Вовед во програмирање', 'проф. д-р Зоран Миловски',
          'amp1', 'Понеделник', '08:00', '10:00', 'Информатика', 1, 'lecture'),
      _s('sch_inf1_2', 'Вовед во програмирање - лаб', 'асист. Симона Петровска',
          'lab1', 'Понеделник', '10:00', '12:00', 'Информатика', 1, 'lab'),
      _s('sch_inf1_3', 'Математика 1', 'проф. д-р Даниела Крстевска',
          'amp2', 'Вторник', '08:00', '10:00', 'Информатика', 1, 'lecture'),
      _s('sch_inf1_4', 'Основи на информатика', 'проф. д-р Иван Јовановски',
          'uc101', 'Среда', '08:00', '10:00', 'Информатика', 1, 'lecture'),
      _s('sch_inf1_5', 'Основи на информатика - вежби', 'асист. Марко Стефановски',
          'uc102', 'Четврток', '12:00', '14:00', 'Информатика', 1, 'exercise'),
      _s('sch_inf1_6', 'Англиски јазик за ИТ', 'лект. Јулија Блажевска',
          'sem1', 'Петок', '10:00', '12:00', 'Информатика', 1, 'lecture'),

      // ── Компјутерско инженерство, година 2 ──
      _s('sch_ke2_1', 'Дигитална електроника', 'проф. д-р Зоран Панделов',
          'amp1', 'Вторник', '10:00', '12:00', 'Компјутерско инженерство', 2, 'lecture'),
      _s('sch_ke2_2', 'Дигитална електроника - лаб', 'асист. Виктор Начевски',
          'lab4', 'Среда', '14:00', '16:00', 'Компјутерско инженерство', 2, 'lab'),
      _s('sch_ke2_3', 'Архитектура на компјутери', 'проф. д-р Роберт Николовски',
          'uc103', 'Четврток', '08:00', '10:00', 'Компјутерско инженерство', 2, 'lecture'),

      // ── Комуникациски мрежи, година 3 ──
      _s('sch_km3_1', 'Безжични мрежи', 'проф. д-р Јован Стаменковски',
          'amp2', 'Понеделник', '14:00', '16:00', 'Комуникациски мрежи', 3, 'lecture'),
      _s('sch_km3_2', 'Протоколи и стандарди', 'проф. д-р Весна Арсова',
          'uc102', 'Среда', '10:00', '12:00', 'Комуникациски мрежи', 3, 'lecture'),
      _s('sch_km3_3', 'Мрежна безбедност', 'проф. д-р Тања Грујовска',
          'lab3', 'Петок', '12:00', '14:00', 'Комуникациски мрежи', 3, 'lab'),
    ];

    final batch = _db.batch();
    for (final e in entries) {
      final ref = _db.collection('schedule').doc(e['id'] as String);
      batch.set(ref, e);
    }
    await batch.commit();
  }

  // ─────────────────────────── PROFESSORS ───────────────────────────

  Future<void> _seedProfessors() async {
    final professors = [
      {
        'id': 'prof_001',
        'name': 'Иван Петровски',
        'title': 'проф. д-р',
        'office': 'Кабинет 201',
        'email': 'ivan.petrovski@finki.ukim.mk',
        'slots': [
          {'id': 'p001_s1', 'day': 'Понеделник', 'time': '12:00 – 14:00', 'room': 'Кабинет 201'},
          {'id': 'p001_s2', 'day': 'Среда', 'time': '10:00 – 12:00', 'room': 'Кабинет 201'},
        ],
      },
      {
        'id': 'prof_002',
        'name': 'Ана Стефановска',
        'title': 'проф. д-р',
        'office': 'Кабинет 115',
        'email': 'ana.stefanovska@finki.ukim.mk',
        'slots': [
          {'id': 'p002_s1', 'day': 'Вторник', 'time': '10:00 – 12:00', 'room': 'Кабинет 115'},
          {'id': 'p002_s2', 'day': 'Четврток', 'time': '14:00 – 16:00', 'room': 'Кабинет 115'},
        ],
      },
      {
        'id': 'prof_003',
        'name': 'Марија Велевска',
        'title': 'проф. д-р',
        'office': 'Кабинет 301',
        'email': 'marija.velevska@finki.ukim.mk',
        'slots': [
          {'id': 'p003_s1', 'day': 'Среда', 'time': '08:00 – 10:00', 'room': 'Кабинет 301'},
          {'id': 'p003_s2', 'day': 'Петок', 'time': '10:00 – 12:00', 'room': 'Кабинет 301'},
        ],
      },
      {
        'id': 'prof_004',
        'name': 'Владимир Трајковски',
        'title': 'проф. д-р',
        'office': 'Кабинет 205',
        'email': 'vladimir.trajkovski@finki.ukim.mk',
        'slots': [
          {'id': 'p004_s1', 'day': 'Понеделник', 'time': '14:00 – 16:00', 'room': 'Кабинет 205'},
          {'id': 'p004_s2', 'day': 'Петок', 'time': '12:00 – 14:00', 'room': 'Кабинет 205'},
        ],
      },
      {
        'id': 'prof_005',
        'name': 'Елена Поповска',
        'title': 'проф. д-р',
        'office': 'Кабинет 401',
        'email': 'elena.popovska@finki.ukim.mk',
        'slots': [
          {'id': 'p005_s1', 'day': 'Вторник', 'time': '12:00 – 14:00', 'room': 'Кабинет 401'},
          {'id': 'p005_s2', 'day': 'Четврток', 'time': '08:00 – 10:00', 'room': 'Кабинет 401'},
        ],
      },
      {
        'id': 'prof_006',
        'name': 'Никола Стојановски',
        'title': 'проф. д-р',
        'office': 'Кабинет 312',
        'email': 'nikola.stojanovski@finki.ukim.mk',
        'slots': [
          {'id': 'p006_s1', 'day': 'Среда', 'time': '12:00 – 14:00', 'room': 'Кабинет 312'},
          {'id': 'p006_s2', 'day': 'Петок', 'time': '08:00 – 10:00', 'room': 'Кабинет 312'},
        ],
      },
    ];

    final batch = _db.batch();
    for (final p in professors) {
      final id = p['id'] as String;
      final data = Map<String, dynamic>.from(p)..remove('id');
      batch.set(_db.collection('professors').doc(id), data);
    }
    await batch.commit();
  }

  Map<String, dynamic> _s(
    String id, String subject, String professor, String room,
    String day, String start, String end,
    String program, int year, String type,
  ) =>
      {
        'id': id,
        'subject': subject,
        'professor': professor,
        'room': room,
        'dayOfWeek': day,
        'startTime': start,
        'endTime': end,
        'program': program,
        'year': year,
        'type': type,
      };

  // ─────────────────────────── EVENTS ───────────────────────────

  Future<void> _seedEvents() async {
    final now = DateTime.now();
    final events = [
      {
        'id': 'evt1',
        'title': 'Хакатон CodeFest 2026',
        'description':
            'Годишниот хакатон на ФИНКИ каде студентите се натпреваруваат во развој на иновативни решенија. '
            'Тимови од 3-5 члена имаат 24 часа да создадат работен прототип. '
            'Наградниот фонд изнесува 150.000 ден.',
        'date': DateTime(now.year, 7, 10, 9, 0).toIso8601String(),
        'location': 'Амфитеатар 1',
        'imageUrl': null,
        'category': 'academic',
        'isPinned': true,
      },
      {
        'id': 'evt2',
        'title': 'Предавање: AI и иднината на технологијата',
        'description':
            'Гостин предавач од Google ќе зборува за примената на вештачката интелигенција '
            'во современата индустрија. Ќе бидат покриени теми како LLM, computer vision '
            'и ethical AI. Отворено за сите студенти.',
        'date': DateTime(now.year, 7, 15, 11, 0).toIso8601String(),
        'location': 'Амфитеатар 2',
        'imageUrl': null,
        'category': 'lecture',
        'isPinned': true,
      },
      {
        'id': 'evt3',
        'title': 'Workshop: Flutter & Firebase',
        'description':
            'Практичен workshop за развој на мобилни апликации со Flutter и Firebase. '
            'Ќе научите State management, Firestore интеграција и deployment. '
            'Потребно е лично лаптоп со инсталиран Flutter SDK.',
        'date': DateTime(now.year, now.month, now.day + 6, 13, 0).toIso8601String(),
        'location': 'Лабораторија 1',
        'imageUrl': null,
        'category': 'workshop',
        'isPinned': false,
      },
      {
        'id': 'evt4',
        'title': 'Кариерен саем ФИНКИ 2026',
        'description':
            'Годишниот кариерен саем каде повеќе од 30 компании од ИТ секторот ги претставуваат '
            'своите можности за вработување и практиканство. Донеси CV и биди подготвен '
            'за on-spot интервјуа!',
        'date': DateTime(now.year, 9, 20, 10, 0).toIso8601String(),
        'location': 'Главна зграда ФИНКИ',
        'imageUrl': null,
        'category': 'career',
        'isPinned': true,
      },
      {
        'id': 'evt5',
        'title': 'Студентска конференција ФИНКИ',
        'description':
            'Студентите ги презентираат своите истражувачки трудови и проекти. '
            'Лучните трудови ќе бидат препорачани за публикација во меѓународни списанија. '
            'Пријавувањето е отворено до 1 октомври.',
        'date': DateTime(now.year, 10, 5, 9, 0).toIso8601String(),
        'location': 'Амфитеатар 1',
        'imageUrl': null,
        'category': 'conference',
        'isPinned': false,
      },
      {
        'id': 'evt6',
        'title': 'Одбрана на дипломски трудови — јулска сесија',
        'description':
            'Јавна одбрана на дипломски и магистерски трудови. '
            'Сите студенти и наставен кадар се поканети да присуствуваат.',
        'date': DateTime(now.year, 7, 1, 10, 0).toIso8601String(),
        'location': 'Амфитеатар 2',
        'imageUrl': null,
        'category': 'academic',
        'isPinned': false,
      },
      {
        'id': 'evt7',
        'title': 'Open Source Day',
        'description':
            'Ден посветен на придонес во open source проекти. '
            'Искусни mentori ќе ви помогнат да направите прв pull request '
            'на реален проект. Сите нивоа на искуство се добредојдени.',
        'date': DateTime(now.year, now.month, now.day + 13, 10, 0).toIso8601String(),
        'location': 'Лабораторија 2',
        'imageUrl': null,
        'category': 'workshop',
        'isPinned': false,
      },
    ];

    final batch = _db.batch();
    for (final e in events) {
      final ref = _db.collection('events').doc(e['id'] as String);
      batch.set(ref, e);
    }
    await batch.commit();
  }
}
