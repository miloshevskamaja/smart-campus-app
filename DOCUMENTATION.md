# Smart Campus — Техничка документација

**Верзија:** 1.0.0+1  
**Платформа:** Android (Flutter)  
**Firebase проект:** faculty-campus-app  
**Последна измена:** јуни 2026

---

## 1. Опис на апликацијата

### Цел и намена

Smart Campus е мобилна апликација наменета за студентите на Факултетот за информатички науки и компјутерско инженерство (ФИНКИ) при Универзитетот „Св. Кирил и Методиј" во Скопје. Апликацијата ги централизира секојдневните студентски активности на кампусот во едно дигитално место.

### Главни функционалности

| Функционалност | Опис |
|---|---|
| Автентикација | Регистрација и најава со e-mail и лозинка |
| Распоред | Персонализиран распоред на часови по програма и година |
| Настани | Список на претстојни настани на факултетот |
| Резервација на простории | Резервирање на сали, лаборатории и амфитеатри |
| QR Check-in | Скенирање QR код за електронска евиденција на присуство |
| Консултации | Пријавување за конзултации кај професори |
| Интерактивна мапа | Google Maps со означени локации на кампусот |
| Профил | Управување со кориснички профил и слика |
| Повеќејазична поддршка | Целосна локализација на македонски и англиски јазик |

### Целна група

Студенти на ФИНКИ запишани на некоја од студиските програми: Компјутерски науки, Компјутерско инженерство, Информатика, Софтверско инженерство, Комуникациски мрежи (1–4 година).

---

## 2. Технологии и архитектура

### 2.1 Stack

| Слој | Технологија | Верзија |
|---|---|---|
| UI Framework | Flutter | 3.35.7 |
| Јазик | Dart | SDK ^3.9.2 |
| State Management | Provider | ^6.1.2 |
| Навигација | go_router | ^14.2.7 |
| Автентикација | Firebase Auth | ^5.3.1 |
| База на податоци | Cloud Firestore | ^5.4.4 |
| Складиште | Firebase Storage | ^12.3.2 |
| Мапи | google_maps_flutter | ^2.14.0 |
| Локација | geolocator | ^13.0.1 |
| QR скенер | mobile_scanner | ^5.2.3 |
| Слики | image_picker | ^1.1.2 |
| Кеширање слики | cached_network_image | ^3.4.1 |
| Линкови | url_launcher | ^6.3.0 |
| UUID | uuid | ^4.5.1 |
| Локализација | flutter_localizations + intl | built-in / ^0.20.2 |
| Пермисии | permission_handler | ^11.3.1 |

### 2.2 State Management — Provider

Апликацијата го користи **Provider** пакетот со `ChangeNotifier` патернот. Секој домен на податоци има свој провајдер кој:

1. Чува состојба (листи, loading, error, success порака)
2. Повикува методи на Service слојот (Firestore операции)
3. Повикува `notifyListeners()` по секоја промена за да ги ребилдува Consumer виџетите

Сите провајдери се регистрирани во `lib/main.dart` преку `MultiProvider`:

```dart
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => AuthProvider()),
    ChangeNotifierProvider(create: (_) => ScheduleProvider()),
    ChangeNotifierProvider(create: (_) => EventProvider()),
    ChangeNotifierProvider(create: (_) => RoomProvider()),
    ChangeNotifierProvider(create: (_) => ConsultationProvider()),
  ],
  ...
)
```

Провајдерите се читаат во екраните преку:
- `context.watch<XProvider>()` — реактивно (ребилдува при промена)
- `context.read<XProvider>()` — еднократно (во event handlers)
- `Consumer<XProvider>` виџет — за парцијален rebuild

### 2.3 Локализација — AppStrings

Апликацијата поддржува **македонски (mk)** и **англиски (en)** јазик без code generation. Имплементацијата е целосно self-contained:

- **`lib/l10n/app_strings.dart`** — класа `AppStrings` со `LocalizationsDelegate<AppStrings>` и `SynchronousFuture`. Секој стринг е getter кој враќа macedонска или англиска вредност врз основа на `_locale.languageCode`.
- **`lib/providers/locale_provider.dart`** — `LocaleProvider extends ChangeNotifier` со `toggleLocale()` метод.
- **`lib/main.dart`** — `locale: context.watch<LocaleProvider>().locale`, `localizationsDelegates: [AppStrings.delegate, ...]`

```dart
// Во секој екран:
final s = AppStrings.of(context);
Text(s.scheduleTitle)   // "Распоред на часови" / "Class Schedule"

// Прекинување јазик:
context.read<LocaleProvider>().toggleLocale();
```

Копчето за промена на јазик (`Icons.language`) е присутно во AppBar на: Почетна, Мапи, Профил и Најава екраните.

> **Напомена за денови во распоредот:** `AppConstants.daysOfWeek` (Firestore клучеви) остануваат на македонски. `AppStrings.daysDisplay` обезбедува преведени имиња за прикажување — индексот го мапира прикажаното ime на Firestore клучот.

### 2.4 Навигација — go_router

Навигацијата е имплементирана со `go_router` и се состои од два нивоа:

**ShellRoute** (со bottom navigation bar):
```
/home        → HomeScreen
/schedule    → ScheduleScreen
/events      → EventsScreen
/consultations → ConsultationsScreen
/map         → MapScreen
/profile     → ProfileScreen
```

**Надворешни рути** (context.push — имаат back копче):
```
/login           → LoginScreen
/register        → RegisterScreen
/rooms           → RoomsScreen
/room-reservation → RoomReservationScreen (прима RoomModel via extra)
/qr              → QrScreen
```

**Route guard** — `redirect` во `createRouter()` (`lib/router/app_router.dart`):
- Неавтентициран корисник → редиректира на `/login`
- Автентициран корисник на `/login` или `/register` → редиректира на `/home`
- Статус `unknown` (се проверува) → не редиректира

`GoRouter` е поврзан со `AuthProvider` преку `refreshListenable`, па автоматски го извршува redirect при промена на auth состојбата.

---

## 3. Структура на проектот

```
faculty_campus_app/
├── lib/
│   ├── main.dart                    # Entry point, Firebase init, MultiProvider, MaterialApp.router
│   ├── firebase_options.dart        # Firebase конфигурација (auto-generated)
│   │
│   ├── models/                      # Data classes со fromJson/toJson
│   │   ├── user_model.dart          # Корисник (uid, email, fullName, studentId, program, year, photo)
│   │   ├── class_schedule_model.dart # Час (subject, professor, room, day, time, type)
│   │   ├── event_model.dart         # Настан (title, description, date, location, category)
│   │   ├── room_model.dart          # Просторија + ReservationModel
│   │   ├── consultation_model.dart  # ProfessorModel, ConsultationSlot, ConsultationSignup
│   │   └── check_in_model.dart      # CheckInModel + LectureQrModel
│   │
│   ├── services/                    # Директна комуникација со Firebase
│   │   ├── auth_service.dart        # register, signIn, signOut, fetchCurrentUser, updateProfile
│   │   ├── schedule_service.dart    # getSchedule, getScheduleForDay, seedDemoSchedule
│   │   ├── event_service.dart       # getEvents, eventsStream, seedDemoEvents
│   │   ├── room_service.dart        # getRooms, getReservationsForRoom, getUserReservations, createReservation
│   │   ├── consultation_service.dart # getProfessors, getSignedUpSlots, signUp, cancelSignup
│   │   ├── check_in_service.dart    # checkIn (QR parse + Firestore), getUserCheckIns
│   │   └── seed_service.dart        # seedAll, isSeeded (seed demo податоци)
│   │
│   ├── l10n/                        # Локализација
│   │   └── app_strings.dart         # AppStrings класа + LocalizationsDelegate (mk/en)
│   │
│   ├── providers/                   # ChangeNotifier state management
│   │   ├── auth_provider.dart       # AuthStatus, user, register, signIn, signOut, updateProfilePhoto
│   │   ├── locale_provider.dart     # Locale состојба, toggleLocale()
│   │   ├── schedule_provider.dart   # schedule list, load, getForDay
│   │   ├── event_provider.dart      # events list, pinnedEvents, upcomingEvents, load
│   │   ├── room_provider.dart       # rooms, reservations, createReservation, cancelReservation
│   │   └── consultation_provider.dart # professors, signedUpSlotIds, signUp, cancelSignup
│   │
│   ├── screens/                     # UI екрани
│   │   ├── auth/
│   │   │   ├── login_screen.dart    # Форма за најава
│   │   │   └── register_screen.dart # Форма за регистрација
│   │   ├── home/
│   │   │   └── home_screen.dart     # Dashboard со распоред, настани, брз пристап
│   │   ├── schedule/
│   │   │   └── schedule_screen.dart # Табови по ден со листа на часови
│   │   ├── events/
│   │   │   └── events_screen.dart   # Листа на настани со категории
│   │   ├── rooms/
│   │   │   ├── rooms_screen.dart    # Листа на простории со филтер
│   │   │   └── room_reservation_screen.dart # Форма за резервација + "Мои резервации"
│   │   ├── consultations/
│   │   │   └── consultations_screen.dart # Професори + пријавување за консултации
│   │   ├── map/
│   │   │   └── map_screen.dart      # Google Maps со маркери и навигација
│   │   ├── qr/
│   │   │   └── qr_screen.dart       # QR скенер за check-in
│   │   └── profile/
│   │       └── profile_screen.dart  # Профил, уредување, слика, seed база
│   │
│   ├── widgets/                     # Повторно употребливи виџети
│   │   ├── main_shell.dart          # Scaffold со NavigationBar (6 таба)
│   │   ├── custom_button.dart       # PrimaryButton, SecondaryButton
│   │   ├── custom_text_field.dart   # CustomTextField со validator
│   │   ├── event_card.dart          # Картичка за настан
│   │   ├── room_card.dart           # Картичка за просторија
│   │   └── schedule_item.dart       # Ред за час во распоред
│   │
│   ├── router/
│   │   └── app_router.dart          # GoRouter со ShellRoute и redirect guard
│   │
│   └── utils/
│       ├── app_theme.dart           # Material 3 тема, бои, стилови
│       └── constants.dart           # AppConstants: collection names, coordinates, enums
│
├── android/                         # Android-специфична конфигурација
│   └── app/
│       ├── google-services.json     # Firebase Android конфиг
│       └── src/main/AndroidManifest.xml # Permissions: CAMERA, INTERNET, LOCATION
│
├── assets/
│   ├── images/                      # Слики
│   └── icons/                       # Иконки
│
└── pubspec.yaml                     # Dependencies
```

---

## 4. Функционалности по екран

### 4.1 Екран за најава — `LoginScreen`

**Датотека:** `lib/screens/auth/login_screen.dart`

Содржи форма со email и лозинка полиња. По Submit повикува `AuthProvider.signIn()` кој повикува `AuthService.signIn()`. При успех, `authStateChanges` stream автоматски го менува `AuthStatus` на `authenticated` и `GoRouter` редиректира на `/home`. При грешка, прикажува `SnackBar` со локализирана порака.

**Firestore:** Чита документ `users/{uid}` по успешна Firebase Auth автентикација.

### 4.2 Екран за регистрација — `RegisterScreen`

**Датотека:** `lib/screens/auth/register_screen.dart`

Форма со: Ime i prezime, email, lozinka, потврда на лозинка, индекс, студиска програма (dropdown), година (dropdown). По Submit повикува `AuthProvider.register()` кој:
1. Создава Firebase Auth корисник
2. Запишува `UserModel` документ во `users/{uid}` во Firestore

**Firestore:** Запишува нов документ во колекцијата `users`.

### 4.3 Почетна страница — `HomeScreen`

**Датотека:** `lib/screens/home/home_screen.dart`

Dashboard со три секции:
- **Брз пристап** — 4 копчиња: QR Check-in, Резервирај, Мапа, Распоред
- **Денес** — часови за тековниот ден (преку `ScheduleProvider.getForDay()`)
- **Претстојни настани** — прикажува 3 претстојни настани (преку `EventProvider.upcomingEvents`)

При `initState` повикува `EventProvider.load()` и `ScheduleProvider.load()` со програмата и годината на корисникот.

**Firestore:** Чита колекции `events` и `schedule`.

### 4.4 Распоред — `ScheduleScreen`

**Датотека:** `lib/screens/schedule/schedule_screen.dart`

`TabBar` со 5 таба (Пон–Пет). Секој таб прикажува `ScheduleItem` виџети за соодветниот ден. Содржи копче за промена на програма/година. `ScheduleProvider.load()` прави Firestore query по `program` и `year`, а `getForDay()` филтрира во меморија.

**Firestore:** Чита `schedule` колекција со `where('program').where('year')`.

### 4.5 Настани — `EventsScreen`

**Датотека:** `lib/screens/events/events_screen.dart`

Листа на настани со филтер по категорија (Сите / Академски / Натпревари / Предавања / Административни / Конференции). Прикачените настани (`isPinned: true`) се прикажуваат прво. `EventService` поддржува и real-time stream (`eventsStream()`).

**Firestore:** Чита `events` колекција, сортирана по `date`.

### 4.6 Простории и резервации — `RoomsScreen` + `RoomReservationScreen`

**Датотеки:**
- `lib/screens/rooms/rooms_screen.dart`
- `lib/screens/rooms/room_reservation_screen.dart`

`RoomsScreen` прикажува листа на простории со филтер по тип (сите / училница / лабораторија / амфитеатар / семинарска). Кликот на просторија отвора `RoomReservationScreen` (преку `context.push('/room-reservation', extra: room)`).

`RoomReservationScreen` има два таба:
1. **Резервирај** — DatePicker, избор на почетно/завршно време, намена. Постоечките резервации за просторијата на избраниот ден се прикажуваат само со „Зафатен" (без детали) за другите корисници.
2. **Мои резервации** — ги прикажува само резервациите на тековниот корисник.

**Firestore операции:**
- `getReservationsForRoom(roomId, date)` → query по `roomId`, клиентско филтрирање по датум
- `getUserReservations(userId)` → query по `userId`, клиентско сортирање по дата
- `createReservation(...)` → пишува нов документ во `reservations`
- `cancelReservation(id)` → брише документ од `reservations`

> **Забелешка:** Firestore не дозволува `.where()` и `.orderBy()` на различни полиња без composite index. Затоа сортирањето и дел од филтрирањето се прават на клиентска страна.

### 4.7 Консултации — `ConsultationsScreen`

**Датотека:** `lib/screens/consultations/consultations_screen.dart`

Два таба:
1. **Професори** — `ExpansionTile` листа на 6 demo професори. Секој има листа на слотови (ден, час, просторија) со „Пријави се" / „Откажи" копче.
2. **Мои пријавувања** — ги прикажува сите слотови за кои е пријавен тековниот корисник.

`ConsultationProvider.load()` паралелно ги вчитува професорите и пријавените слотови (`Future.wait`). `isSignedUp(slotId)` проверува дали корисникот е пријавен за одреден слот.

**Firestore операции:**
- `getProfessors()` → чита `professors` колекција
- `getSignedUpSlots(userId)` → чита `consultation_signups` по `studentId`
- `signUp(...)` → проверка за дупликат, па пишување во `consultation_signups`
- `cancelSignup(slotId, studentId)` → брише документ

### 4.8 Мапа — `MapScreen`

**Датотека:** `lib/screens/map/map_screen.dart`

Google Map центрирана на ФИНКИ (42.00465, 21.40903) со:
- **9 именувани маркери** во различни бои (амфитеатри=сини, лаборатории=зелени, служба/деканат=портокалови, библиотека=виолетови, кафетерија=жолти, главна=азурни)
- **InfoWindow** на тап на маркер
- **Хоризонтален скролабилен список** на чипови за брзо фокусирање на локација — бојата на чипот одговара на бојата на маркерот
- **„Насочи ме до ФИНКИ"** копче кое отвора Google Maps навигација (`google.navigation:q=42.00465,21.40903`)
- **Моментална локација** на корисникот (geolocator)

**Локациски услуги:** `Geolocator.isLocationServiceEnabled()`, `checkPermission()`, `requestPermission()`, `getCurrentPosition()` — со обработка на `denied` и `deniedForever` случаи.

### 4.9 QR Check-in — `QrScreen`

**Датотека:** `lib/screens/qr/qr_screen.dart`

Го активира задниот фотоапарат преку `MobileScannerController`. Кога ќе се скенира QR код:
1. `CheckInService.checkIn()` го парсира JSON (`LectureQrModel`)
2. Проверува дали QR е валиден (`validUntil`)
3. Проверува за дупликат во Firestore
4. Запишува `CheckInModel` во `check_ins`
5. Прикажува успешна картичка со детали за предавањето

QR кодот треба да содржи JSON со: `lectureId`, `subject`, `professor`, `room`, `validUntil`.

**Camera features:**
- `CameraFacing.back` — задна камера
- `DetectionSpeed.noDuplicates` — избегнува повеќекратно скенирање
- Torch/фенер копче
- Визуелен overlay со агли

### 4.10 Профил — `ProfileScreen`

**Датотека:** `lib/screens/profile/profile_screen.dart`

Содржи:
- **Слика на профил** — `ClipOval` со `Image.memory` (base64) или иницијал fallback; копче со камера иконка за уредување
- **Уредување на профил** — in-place форма за промена на: Имe, Индекс, Програма, Година
- **Seed база** копче — `SeedService.seedAll()` за наполнување на demo податоци (видливо само ако базата е празна)
- **Одјава** копче

**Слика на профил (Camera Services):**
1. Кликот отвора `BottomSheet` со избор: Камера / Галерија
2. `ImagePicker().pickImage(source, maxWidth: 400, imageQuality: 60)`
3. `xFile.readAsBytes()` → `Uint8List`
4. `base64Encode(bytes)` → String
5. Зачувување во Firestore поле `profileImageBase64` на `users/{uid}`
6. При прикажување: `base64Decode(profileImageBase64)` → `Image.memory()`

> **Зошто base64?** Firebase Storage имаше мрежна грешка (Code: -13040, HttpResult: 0 — не може да се достигне storage.googleapis.com). Base64-in-Firestore решение ги избегнува Storage сервисите и работи директно преку Firestore.

---

## 5. Firebase структура

### 5.1 Authentication

Firebase Auth со **email/password** провајдер.

```
Firebase Auth User:
  uid          String   (автоматски генериран)
  email        String
  password     String   (хеширана, не е видлива)
```

**Flow:**
1. `register()` → `createUserWithEmailAndPassword()` + `_firestore.set(userModel)`
2. `signIn()` → `signInWithEmailAndPassword()` + `_firestore.get(users/{uid})`
3. `signOut()` → `_auth.signOut()`
4. `authStateChanges` stream → автоматска реставрација на сесија

### 5.2 Firestore колекции

#### `users/{uid}`
```
uid              String    Firebase Auth UID
email            String    email адреса
fullName         String    Целосно ime
studentId        String    Индекс (напр. "211507")
program          String    Студиска програма
year             int       Година на студии (1–4)
createdAt        String    ISO 8601 датум
photoUrl         String?   URL до слика (Firebase Storage — опционален)
profileImageBase64 String? Base64-енкодирана слика (Firestore)
```

#### `schedule/{docId}`
```
id         String   (doc ID)
subject    String   Назив на предметот
professor  String   Ime на предавачот
room       String   Просторија
dayOfWeek  String   "Понеделник" | "Вторник" | ... | "Петок"
startTime  String   "09:00"
endTime    String   "10:30"
program    String   Студиска програма
year       int      Година
type       String   "lecture" | "lab" | "exercise" | "seminar"
```

#### `events/{docId}`
```
id          String   (doc ID)
title       String   Наслов
description String   Опис
date        String   ISO 8601 датум
location    String   Локација
category    String   "academic" | "competition" | "lecture" | "administrative" | "conference"
isPinned    bool     Дали е закачен (прикажан прво)
imageUrl    String?  URL до слика
```

#### `rooms/{docId}`
```
id         String   (doc ID)
name       String   Назив на просторијата
building   String   Крило / зграда
capacity   int      Капацитет (луѓе)
type       String   "classroom" | "lab" | "amphitheater" | "seminar"
amenities  List     ["Проектор", "Компјутери", ...]
```

#### `reservations/{uuid}`
```
id         String   UUID v4
roomId     String   Референца на rooms/{docId}
roomName   String   Назив на просторијата (денормализирано)
userId     String   Firebase Auth UID
userName   String   Целосно ime на корисникот
date       String   ISO 8601 датум
startTime  String   "10:00"
endTime    String   "12:00"
purpose    String   Намена на резервацијата
createdAt  String   ISO 8601 датум
```

#### `professors/{docId}`
```
id      String   (doc ID, напр. "prof_001")
name    String   Целосно ime
title   String   Титула (напр. "проф. д-р")
office  String   Канцеларија
email   String   e-mail
slots   List     [ { id, day, time, room } ]
```

Demo податоци: 6 професори (prof_001 – prof_006) со по 2 слота.

#### `consultation_signups/{uuid}`
```
id             String   UUID v4
slotId         String   ID на слотот во professors.slots
professorId    String   Референца на professors/{docId}
professorName  String   Ime на професорот
studentId      String   Firebase Auth UID
studentName    String   Ime на студентот
day            String   Ден
time           String   Час
room           String   Просторија
createdAt      String   ISO 8601 датум
```

#### `check_ins/{uuid}`
```
id         String   UUID v4
userId     String   Firebase Auth UID
lectureId  String   ID на предавањето (од QR)
subject    String   Назив на предметот
professor  String   Ime на предавачот
timestamp  String   ISO 8601 датум и час
```

#### `lectures/{docId}` *(опционална — за генерирање QR кодови)*
Не е автоматски сидирана. QR кодот треба да содржи JSON со полиња дефинирани во `LectureQrModel`.

### 5.3 Firebase Storage

Конфигурирана во `firebase_options.dart` (storageBucket). Тековно не се користи поради мрежни ограничувања — сликите се чуваат како base64 во Firestore. Структурата за иднина:

```
profile_images/{uid}.jpg    # Слика на профил
```

---

## 6. Имплементирани компоненти

### State Management 

**Пакет:** `provider: ^6.1.2`

| Провајдер | Датотека | Управувана состојба |
|---|---|---|
| `AuthProvider` | `lib/providers/auth_provider.dart` | `AuthStatus`, `UserModel`, `isLoading`, `errorMessage` |
| `ScheduleProvider` | `lib/providers/schedule_provider.dart` | `List<ClassScheduleModel>`, `selectedProgram`, `selectedYear` |
| `EventProvider` | `lib/providers/event_provider.dart` | `List<EventModel>`, `pinnedEvents`, `upcomingEvents` |
| `RoomProvider` | `lib/providers/room_provider.dart` | `List<RoomModel>`, `currentRoomReservations`, `userReservations` |
| `ConsultationProvider` | `lib/providers/consultation_provider.dart` | `List<ProfessorModel>`, `Set<String> signedUpSlotIds` |

Клучни методи:
- `AuthProvider._onAuthStateChanged()` — реагира на Firebase Auth stream
- `ScheduleProvider.getForDay(String day)` — синхроно филтрирање во меморија
- `ConsultationProvider.load()` — паралелни Firestore повици со `Future.wait()`
- `RoomProvider.createReservation()` — по успех автоматски повикува `loadUserReservations()`

### Authentication 

**Датотеки:** `lib/services/auth_service.dart`, `lib/providers/auth_provider.dart`, `lib/router/app_router.dart`

- **Регистрација:** `AuthService.register()` — `createUserWithEmailAndPassword()` + `Firestore.set()`
- **Најава:** `AuthService.signIn()` — `signInWithEmailAndPassword()` + `Firestore.get()`
- **Одјава:** `AuthProvider.signOut()` — `FirebaseAuth.signOut()`
- **Persistence:** `authStateChanges` stream во `AuthProvider` конструктор — автоматски ја реставрира сесијата при рестарт
- **Route guard:** `redirect` во `app_router.dart:26` — `if (!isAuth && !isOnAuth) return '/login'`
- **Error mapping:** `_mapFirebaseError(code)` во `auth_provider.dart:162` — локализирани пораки за грешки

### Custom UI Elements 

**Датотеки:** `lib/widgets/`

| Виџет | Датотека | Опис |
|---|---|---|
| `PrimaryButton` | `custom_button.dart:4` | Целоширок копче со loading spinner и опционална иконка |
| `SecondaryButton` | `custom_button.dart:51` | Outlined копче со иста структура |
| `CustomTextField` | `custom_text_field.dart` | TextField со validator, prefixIcon, obscureText |
| `EventCard` | `event_card.dart` | Картичка за настан со категорија, датум, локација |
| `RoomCard` | `room_card.dart` | Картичка за просторија со тип, капацитет, amenities |
| `ScheduleItem` | `schedule_item.dart` | Ред за час со боја по тип, час, просторија |
| `MainShell` | `main_shell.dart` | `NavigationBar` со 6 дестинации и автоматски active state |
| `AppTheme` | `utils/app_theme.dart` | Целосна Material 3 тема: `primary=#1565C0`, `accent=#FF6F00` |

### Web Services 

**Firestore:** Сите 7 колекции со CRUD операции (`lib/services/`)  
**Firebase Auth:** REST автентикација преку SDK  
**Google Maps:** `google_maps_flutter` — маркери, InfoWindow, camera control (`map_screen.dart:36`)  
**url_launcher:** `launchUrl(Uri.parse('google.navigation:q=...'))` — надворешен навигациски сервис (`map_screen.dart:_navigateToFinki`)

### Location Services 

**Датотека:** `lib/screens/map/map_screen.dart`  
**Пакет:** `geolocator: ^13.0.1`

```dart
// map_screen.dart:69 — _requestLocation()
Geolocator.isLocationServiceEnabled()
Geolocator.checkPermission()
Geolocator.requestPermission()
Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high)
```

Обработени случаи:
- Локациски сервис исклучен — порака за грешка
- Пермисија одбиена — порака за грешка
- Пермисија трајно одбиена — упатување до поставки
- Успешна локација — додавање маркер на картата

### Camera Services 

**Два различни контекста на употреба:**

**1. QR скенирање** — `lib/screens/qr/qr_screen.dart`  
Пакет: `mobile_scanner: ^5.2.3`
```dart
MobileScannerController(
  detectionSpeed: DetectionSpeed.noDuplicates,
  facing: CameraFacing.back,      // задна камера
)
// Torch toggle: _scannerController.toggleTorch()
```

**2. Слика на профил** — `lib/screens/profile/profile_screen.dart:_pickImage()`  
Пакет: `image_picker: ^1.1.2`
```dart
ImagePicker().pickImage(
  source: ImageSource.camera,   // или ImageSource.gallery
  maxWidth: 400,
  maxHeight: 400,
  imageQuality: 60,
)
```

### Data Handling 

**Models со JSON serialization:** 9 data класи, секоја со `fromJson()` / `toJson()`

| Model | Датотека |
|---|---|
| `UserModel` | `models/user_model.dart` |
| `ClassScheduleModel` | `models/class_schedule_model.dart` |
| `EventModel` | `models/event_model.dart` |
| `RoomModel` + `ReservationModel` | `models/room_model.dart` |
| `ProfessorModel` + `ConsultationSlot` + `ConsultationSignup` | `models/consultation_model.dart` |
| `CheckInModel` + `LectureQrModel` | `models/check_in_model.dart` |

**CRUD операции:**
- **Create:** `createReservation`, `signUp`, `checkIn`, `register`
- **Read:** `getRooms`, `getSchedule`, `getEvents`, `getProfessors`, `getUserReservations`
- **Update:** `updateProfile`, `updateProfilePhotoBase64`
- **Delete:** `cancelReservation`, `cancelSignup`

**Base64 encoding** — `lib/providers/auth_provider.dart:updateProfilePhoto()`:
```dart
final base64Str = base64Encode(imageBytes);    // dart:convert
await _authService.updateProfilePhotoBase64(uid, base64Str);
```

**Клиентско сортирање** — `lib/services/room_service.dart:getUserReservations()`:
```dart
list.sort((a, b) => a.date.compareTo(b.date));
```

**Duplicate prevention** — `lib/services/consultation_service.dart:signUp()` и `lib/services/check_in_service.dart:checkIn()`: query пред insert.

**Seed service** — `lib/services/seed_service.dart:seedAll()`: еднократно наполнување на Firestore со demo податоци (9 простории, 6 настани, 6 предмети во распоред, 6 професори).

### Navigation 

**Пакет:** `go_router: ^14.2.7`  
**Датотека:** `lib/router/app_router.dart`

- `ShellRoute` — `MainShell` со `NavigationBar` за 6 главни дестинации
- `GoRoute` — 5 надворешни рути (login, register, rooms, room-reservation, qr)
- `context.go()` — промена на таб (без back stack)
- `context.push()` — навигација со back копче
- `context.pop()` — враќање назад
- `state.extra as RoomModel` — пренос на данок меѓу рути
- `redirect` со `refreshListenable: authProvider` — автоматски route guard

### Повеќе од 7 екрани 

Апликацијата содржи **11 екрани:**

| # | Екран | Датотека | Рута |
|---|---|---|---|
| 1 | Најава | `screens/auth/login_screen.dart` | `/login` |
| 2 | Регистрација | `screens/auth/register_screen.dart` | `/register` |
| 3 | Почетна | `screens/home/home_screen.dart` | `/home` |
| 4 | Распоред | `screens/schedule/schedule_screen.dart` | `/schedule` |
| 5 | Настани | `screens/events/events_screen.dart` | `/events` |
| 6 | Консултации | `screens/consultations/consultations_screen.dart` | `/consultations` |
| 7 | Мапа | `screens/map/map_screen.dart` | `/map` |
| 8 | Профил | `screens/profile/profile_screen.dart` | `/profile` |
| 9 | Листа на простории | `screens/rooms/rooms_screen.dart` | `/rooms` |
| 10 | Резервација | `screens/rooms/room_reservation_screen.dart` | `/room-reservation` |
| 11 | QR Check-in | `screens/qr/qr_screen.dart` | `/qr` |

---

## 7. Инсталација и стартување

### 7.1 Предуслови

- Flutter SDK 3.35.7+ ([flutter.dev/docs/get-started/install](https://flutter.dev/docs/get-started/install))
- Android Studio или VS Code со Flutter extension
- Android SDK (API 21+)
- Firebase проект со овозможени сервиси: Authentication (Email/Password), Cloud Firestore, Storage
- Google Maps API Key (Android)

### 7.2 Чекори за подесување

**1. Клонирање / отворање на проектот**
```bash
cd faculty_campus_app
flutter pub get
```

**2. Firebase конфигурација**

Поставете реален `google-services.json` во `android/app/google-services.json` и `lib/firebase_options.dart` генериран со Firebase CLI:
```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

**3. Google Maps API Key**

Во `android/app/src/main/AndroidManifest.xml`, заменете го placeholder со реален кључ:
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_GOOGLE_MAPS_API_KEY"/>
```

**4. Firestore правила** (за development)
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

**5. Наполнување на базата**

Влезете во апликацијата, одете на Профил → копче **„Наполни база"**. Ова ги сидира demo податоците во Firestore (простории, распоред, настани, професори).

### 7.3 Стартување

```bash
# Поврзете Android уред или стартувајте емулатор
flutter run

# Release build
flutter build apk --release
```

### 7.4 Потребни Android пермисии

Дефинирани во `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
```

---

