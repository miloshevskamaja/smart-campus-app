import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

class AppStrings {
  const AppStrings(this._locale);
  final Locale _locale;
  bool get _mk => _locale.languageCode == 'mk';

  static AppStrings of(BuildContext context) =>
      Localizations.of<AppStrings>(context, AppStrings)!;

  static const LocalizationsDelegate<AppStrings> delegate = _Delegate();

  // ── App ──────────────────────────────────────────────────────────────
  String get appSubtitle =>
      _mk ? 'ФИНКИ Студентска Апликација' : 'FINKI Student Application';

  // ── Navigation ───────────────────────────────────────────────────────
  String get navHome => _mk ? 'Дома' : 'Home';
  String get navSchedule => _mk ? 'Распоред' : 'Schedule';
  String get navEvents => _mk ? 'Настани' : 'Events';
  String get navConsultations => _mk ? 'Конс.' : 'Cons.';
  String get navMap => _mk ? 'Мапа' : 'Map';
  String get navProfile => _mk ? 'Профил' : 'Profile';

  // ── Common ───────────────────────────────────────────────────────────
  String get all => _mk ? 'Сите' : 'All';
  String get retry => _mk ? 'Обиди се повторно' : 'Try again';
  String get cancel => _mk ? 'Откажи' : 'Cancel';
  String get save => _mk ? 'Зачувај' : 'Save';
  String get yes => _mk ? 'Да' : 'Yes';
  String get no => _mk ? 'Не' : 'No';
  String get next => _mk ? 'Следно' : 'Next';
  String get back => _mk ? 'Назад' : 'Back';
  String get edit => _mk ? 'Уреди' : 'Edit';
  String get close => _mk ? 'Затвори' : 'Close';
  String get apply => _mk ? 'Примени' : 'Apply';
  String get language => _mk ? 'Јазик' : 'Language';
  String get switchLanguage => _mk ? 'English' : 'Македонски';

  // ── Auth — Login ─────────────────────────────────────────────────────
  String get loginBtn => _mk ? 'Најава' : 'Sign In';
  String get emailLabel => _mk ? 'Email адреса' : 'Email address';
  String get emailHint => _mk ? 'student@finki.ukim.mk' : 'student@finki.ukim.mk';
  String get emailRequired => _mk ? 'Внеси email адреса' : 'Enter email address';
  String get emailInvalid => _mk ? 'Невалидна email адреса' : 'Invalid email address';
  String get passwordLabel => _mk ? 'Лозинка' : 'Password';
  String get passwordRequired => _mk ? 'Внеси лозинка' : 'Enter password';
  String get passwordMinLength =>
      _mk ? 'Лозинката мора да има минимум 6 знаци' : 'Password must be at least 6 characters';
  String get forgotPassword => _mk ? 'Ја заборавив лозинката' : 'Forgot password';
  String get noAccount => _mk ? 'Немаш профил? ' : "Don't have an account? ";
  String get registerLink => _mk ? 'Регистрирај се' : 'Register';

  // ── Auth — Register ───────────────────────────────────────────────────
  String get registerTitle => _mk ? 'Регистрација' : 'Registration';
  String get alreadyAccount => _mk ? 'Веќе имаш профил? Најави се' : 'Already have an account? Sign In';
  String get stepPersonal => _mk ? 'Лични' : 'Personal';
  String get stepStudies => _mk ? 'Студии' : 'Studies';
  String get stepAccess => _mk ? 'Пристап' : 'Access';
  String get personalInfoTitle => _mk ? 'Лични информации' : 'Personal Information';
  String get personalInfoSub => _mk ? 'Внеси ги твоите лични податоци' : 'Enter your personal details';
  String get fullNameLabel => _mk ? 'Целосно ime' : 'Full name';
  String get fullNameHint => _mk ? 'Марко Марковски' : 'John Smith';
  String get fullNameRequired =>
      _mk ? 'Внеси го своето ime (мин. 3 знаци)' : 'Enter your name (min. 3 chars)';
  String get studentIdLabel => _mk ? 'Индекс број' : 'Student ID';
  String get studentIdRequired => _mk ? 'Внеси го твојот индекс' : 'Enter your student ID';
  String get academicTitle => _mk ? 'Студиска програма' : 'Study Program';
  String get academicSub => _mk ? 'Избери ја твојата програма и година' : 'Choose your program and year';
  String get programLabel => _mk ? 'Програма' : 'Program';
  String get yearOfStudyLabel => _mk ? 'Година на студии' : 'Year of study';
  String get yearSuffix => _mk ? 'год.' : 'yr.';
  String get credentialsTitle => _mk ? 'Пристапни податоци' : 'Access credentials';
  String get credentialsSub =>
      _mk ? 'Создади email и лозинка за најава' : 'Create email and password for login';
  String get confirmPasswordLabel => _mk ? 'Потврди лозинка' : 'Confirm password';
  String get passwordMinChars => _mk ? 'Минимум 6 знаци' : 'Minimum 6 characters';
  String get passwordMismatch => _mk ? 'Лозинките не се совпаѓаат' : 'Passwords do not match';

  // ── Home ─────────────────────────────────────────────────────────────
  String get greetingMorning => _mk ? 'Добро утро' : 'Good morning';
  String get greetingAfternoon => _mk ? 'Добар ден' : 'Good afternoon';
  String get greetingEvening => _mk ? 'Добра вечер' : 'Good evening';
  String get student => _mk ? 'Студент' : 'Student';
  String get quickAccess => _mk ? 'Брз пристап' : 'Quick Access';
  String get qrCheckin => 'QR Check-in';
  String get reserveBtn => _mk ? 'Резервирај' : 'Reserve';
  String get todaySection => _mk ? 'Денес' : 'Today';
  String get seeAll => _mk ? 'Сите' : 'See all';
  String get upcomingEvents => _mk ? 'Претстојни настани' : 'Upcoming Events';
  String get noClassesToday => _mk ? 'Нема часови денес' : 'No classes today';
  String get noUpcomingEvents => _mk ? 'Нема претстојни настани' : 'No upcoming events';

  // ── Schedule ─────────────────────────────────────────────────────────
  String get scheduleTitle => _mk ? 'Распоред на часови' : 'Class Schedule';
  String get filterByProgram =>
      _mk ? 'Филтрирај по програма и година' : 'Filter by program and year';
  String noClassesForDay(String displayDay) =>
      _mk ? 'Нема часови во $displayDay' : 'No classes on $displayDay';

  List<String> get daysDisplay => _mk
      ? ['Понеделник', 'Вторник', 'Среда', 'Четврток', 'Петок']
      : ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];

  String scheduleTypeLabel(String type) {
    if (_mk) {
      switch (type) {
        case 'lecture': return 'Предавање';
        case 'lab': return 'Лабораторија';
        case 'exercise': return 'Аудиториска вежба';
        case 'seminar': return 'Семинар';
        default: return type;
      }
    } else {
      switch (type) {
        case 'lecture': return 'Lecture';
        case 'lab': return 'Lab';
        case 'exercise': return 'Exercise';
        case 'seminar': return 'Seminar';
        default: return type;
      }
    }
  }

  // ── Events ───────────────────────────────────────────────────────────
  String get eventsTitle => _mk ? 'Настани и огласи' : 'Events & Notices';
  String get noEventsInCategory =>
      _mk ? 'Нема настани во оваа категорија' : 'No events in this category';
  String get pinnedNotice => _mk ? 'Закачен оглас' : 'Pinned notice';

  Map<String, String> get eventCategories => _mk
      ? {
          'all': 'Сите',
          'academic': 'Академски',
          'competition': 'Натпревари',
          'lecture': 'Предавања',
          'conference': 'Конференции',
          'administrative': 'Административно',
        }
      : {
          'all': 'All',
          'academic': 'Academic',
          'competition': 'Competitions',
          'lecture': 'Lectures',
          'conference': 'Conferences',
          'administrative': 'Administrative',
        };

  String eventCategoryLabel(String category) {
    if (_mk) {
      switch (category) {
        case 'competition': return 'Натпревар';
        case 'lecture': return 'Предавање';
        case 'academic': return 'Академски';
        case 'conference': return 'Конференција';
        case 'administrative': return 'Административно';
        default: return 'Општо';
      }
    } else {
      switch (category) {
        case 'competition': return 'Competition';
        case 'lecture': return 'Lecture';
        case 'academic': return 'Academic';
        case 'conference': return 'Conference';
        case 'administrative': return 'Administrative';
        default: return 'General';
      }
    }
  }

  // ── Rooms ────────────────────────────────────────────────────────────
  String get roomsTitle => _mk ? 'Резервација на простории' : 'Room Reservation';
  String get roomsTab => _mk ? 'Простории' : 'Rooms';
  String get myReservationsTab => _mk ? 'Моите резервации' : 'My Reservations';
  String get noRoomsInCategory =>
      _mk ? 'Нема простории во оваа категорија' : 'No rooms in this category';
  String get noActiveReservations =>
      _mk ? 'Немаш активни резервации' : 'No active reservations';
  String get cancelReservationTitle =>
      _mk ? 'Откажи резервација' : 'Cancel Reservation';
  String get cancelReservationMsg =>
      _mk ? 'Дали сакаш да ја откажеш оваа резервација?' : 'Do you want to cancel this reservation?';
  String get yesCancelBtn => _mk ? 'Да, откажи' : 'Yes, cancel';
  String get reserveSlot => _mk ? 'Резервирај термин' : 'Reserve slot';

  Map<String, String> get roomTypeFilters => _mk
      ? {
          'all': 'Сите',
          'amphitheater': 'Амфитеатри',
          'classroom': 'Училници',
          'lab': 'Лаборатории',
          'seminar': 'Семинарски',
        }
      : {
          'all': 'All',
          'amphitheater': 'Amphitheaters',
          'classroom': 'Classrooms',
          'lab': 'Labs',
          'seminar': 'Seminar rooms',
        };

  String roomTypeLabel(String type) {
    if (_mk) {
      switch (type) {
        case 'classroom': return 'Училница';
        case 'lab': return 'Лабораторија';
        case 'amphitheater': return 'Амфитеатар';
        case 'seminar': return 'Семинарска соба';
        default: return type;
      }
    } else {
      switch (type) {
        case 'classroom': return 'Classroom';
        case 'lab': return 'Laboratory';
        case 'amphitheater': return 'Amphitheater';
        case 'seminar': return 'Seminar room';
        default: return type;
      }
    }
  }

  // ── Room Reservation Form ─────────────────────────────────────────────
  String reserveTitle(String roomName) =>
      _mk ? 'Резервирај · $roomName' : 'Reserve · $roomName';
  String get dateLabel => _mk ? 'Датум' : 'Date';
  String get existingReservations =>
      _mk ? 'Постојни резервации' : 'Existing reservations';
  String get roomFreeOnDay =>
      _mk ? 'Просторијата е слободна на избраниот ден!' : 'Room is free on the selected day!';
  String get occupied => _mk ? 'Зафатен' : 'Occupied';
  String get startTimeLabel => _mk ? 'Почеток' : 'Start';
  String get endTimeLabel => _mk ? 'Крај' : 'End';
  String get purposeLabel => _mk ? 'Цел на резервацијата' : 'Reservation purpose';
  String get purposeHint =>
      _mk ? 'Пр. Групна работа по Алгоритми' : 'E.g. Group study for Algorithms';
  String get purposeRequired =>
      _mk ? 'Внеси цел на резервацијата' : 'Enter reservation purpose';
  String get confirmReservation => _mk ? 'Потврди резервација' : 'Confirm Reservation';
  String get reservationSuccess =>
      _mk ? 'Резервацијата е успешно направена!' : 'Reservation made successfully!';
  String get startBeforeEnd =>
      _mk ? 'Почетното време мора да биде пред крајното!' : 'Start time must be before end time!';
  String get seats => _mk ? 'места' : 'seats';
  String get dateLocale => _mk ? 'mk' : 'en';

  // ── Consultations ─────────────────────────────────────────────────────
  String get consultationsTitle => _mk ? 'Консултации' : 'Consultations';
  String get professorsTab => _mk ? 'Професори' : 'Professors';
  String get mySignupsTab => _mk ? 'Мои пријавувања' : 'My Signups';
  String get noConsultations =>
      _mk ? 'Нема достапни консултации' : 'No consultations available';
  String get noConsultationsHint => _mk
      ? 'Наполни ја базата преку Профил → Наполни ја базата'
      : 'Seed the database via Profile → Seed Database';
  String get consultationSlots =>
      _mk ? 'Термини за консултации' : 'Consultation slots';
  String get signUpBtn => _mk ? 'Пријави се' : 'Sign Up';
  String get noActiveSignups => _mk ? 'Немаш активни пријавувања' : 'No active signups';
  String get noSignupsHint => _mk
      ? 'Одди на таб "Професори" и пријави се за термин'
      : 'Go to "Professors" tab and sign up for a slot';
  String get cancelSignupTitle => _mk ? 'Откажи пријавување' : 'Cancel Signup';
  String get cancelSignupMsg => _mk
      ? 'Дали сакаш да го откажеш пријавувањето за овој термин?'
      : 'Do you want to cancel your signup for this slot?';
  String get registeredBadge => _mk ? 'Пријавен' : 'Signed up';
  String signUpSuccess(String profName) => _mk
      ? 'Успешно се пријавивте кај $profName!'
      : 'Successfully signed up with $profName!';

  // ── Map ───────────────────────────────────────────────────────────────
  String get mapTitle => _mk ? 'Мапа на кампусот' : 'Campus Map';
  String get navigateToFinki => _mk ? 'Насочи ме до ФИНКИ' : 'Navigate to FINKI';
  String get locationDisabled =>
      _mk ? 'Локациските услуги се исклучени.' : 'Location services are disabled.';
  String get locationDenied =>
      _mk ? 'Пермисијата за локација е одбиена.' : 'Location permission denied.';
  String get locationDeniedForever => _mk
      ? 'Пермисијата е трајно одбиена. Овозможи ја во Поставки.'
      : 'Permission permanently denied. Enable it in Settings.';
  String get locationGetting =>
      _mk ? 'Добивање моментална локација...' : 'Getting current location...';
  String get locationErrorMsg =>
      _mk ? 'Грешка при добивање локација.' : 'Error getting location.';
  String get myLocation => _mk ? 'Моја локација' : 'My location';
  String get myLocationTooltip => _mk ? 'Моја локација' : 'My location';
  String get showCampusTooltip => _mk ? 'Прикажи цел кампус' : 'Show full campus';
  String get keyLocations => _mk ? 'Клучни локации' : 'Key locations';
  String get tryAgain => _mk ? 'Обиди' : 'Retry';

  // ── QR Check-in ──────────────────────────────────────────────────────
  String get qrTitle => 'QR Check-in';
  String get qrInstruction =>
      _mk ? 'Насочи ја камерата кон QR кодот' : 'Point camera at the QR code';
  String get qrHint => _mk
      ? 'Скенирај го QR кодот кој го прикажал предавачот за да регистрираш присуство.'
      : 'Scan the QR code shown by your lecturer to register attendance.';
  String get qrSuccess => _mk ? 'Присуството е регистрирано!' : 'Attendance registered!';
  String get qrSubject => _mk ? 'Предмет' : 'Subject';
  String get qrLecturer => _mk ? 'Предавач' : 'Lecturer';
  String get qrTime => _mk ? 'Време' : 'Time';
  String get qrScanAgain => _mk ? 'Скенирај повторно' : 'Scan again';

  // ── Profile ──────────────────────────────────────────────────────────
  String get profileTitle => _mk ? 'Мој профил' : 'My Profile';
  String get indexPrefix => _mk ? 'Индекс:' : 'Index:';
  String get academicInfoTitle => _mk ? 'Академски информации' : 'Academic Information';
  String get contactInfoTitle => _mk ? 'Контактни информации' : 'Contact Information';
  String get editProfileTitle => _mk ? 'Уреди профил' : 'Edit Profile';
  String get yearLabel => _mk ? 'Година' : 'Year';
  String get saveChanges => _mk ? 'Зачувај промени' : 'Save Changes';
  String get fullNameEditRequired =>
      _mk ? 'Внеси цело ime (мин. 3 знаци)' : 'Enter your name (min. 3 chars)';
  String get studentIdEditRequired => _mk ? 'Внеси индекс број' : 'Enter student ID';
  String get qrCheckinSubtitle =>
      _mk ? 'Скенирај присуство на предавање' : 'Scan attendance at class';
  String get myReservationsItem => _mk ? 'Мои резервации' : 'My Reservations';
  String get myReservationsSubtitle =>
      _mk ? 'Прегледај ги твоите резервации' : 'View your reservations';
  String get seedDatabaseFull => _mk ? 'Наполни ја базата' : 'Seed Database';
  String get seedSubtitle =>
      _mk ? 'Додади простории, распоред и настани' : 'Add rooms, schedule and events';
  String seedError(Object e) => _mk ? 'Грешка: $e' : 'Error: $e';
  String get profileSaved => _mk ? 'Профилот е успешно зачуван!' : 'Profile saved successfully!';
  String get signOut => _mk ? 'Одјави се' : 'Sign Out';
  String get signOutTitle => _mk ? 'Одјава' : 'Sign Out';
  String get signOutMsg => _mk ? 'Дали сакаш да се одјавиш?' : 'Do you want to sign out?';
  String get seedDatabase => _mk ? 'Наполни база' : 'Seed Database';
  String get seedSuccess => _mk ? 'Базата е успешно наполнета!' : 'Database seeded successfully!';
  String get choosePhoto => _mk ? 'Избери слика' : 'Choose photo';
  String get cameraOption => _mk ? 'Камера' : 'Camera';
  String get galleryOption => _mk ? 'Галерија' : 'Gallery';
  String get photoSaved => _mk ? 'Сликата е успешно зачувана!' : 'Photo saved successfully!';
  String get photoError => _mk ? 'Грешка при upload на сликата.' : 'Error uploading photo.';
  String get fieldEmail => 'Email';
  String get fieldStudentId => _mk ? 'Индекс' : 'Student ID';
  String get fieldProgram => _mk ? 'Програма' : 'Program';
  String get fieldYear => _mk ? 'Година' : 'Year';
  String get fieldFullName => _mk ? 'Целосно ime' : 'Full name';
  String get editTooltip => _mk ? 'Уреди' : 'Edit';
}

class _Delegate extends LocalizationsDelegate<AppStrings> {
  const _Delegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'mk' || locale.languageCode == 'en';

  @override
  Future<AppStrings> load(Locale locale) =>
      SynchronousFuture(AppStrings(locale));

  @override
  bool shouldReload(_Delegate old) => false;
}
