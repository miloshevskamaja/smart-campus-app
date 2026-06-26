# 🎓 Smart Campus App

A mobile application for students of the Faculty of Computer Science and Engineering (FINKI) at Ss. Cyril and Methodius University in Skopje. Built with Flutter and Firebase, Smart Campus centralizes everyday campus activities into a single digital assistant.

---

## 📱 Features

- **Authentication** — Register and log in with email and password. Session persists across app restarts.
- **Class Schedule** — Weekly timetable filtered by study program and year.
- **Events & Announcements** — Faculty events with category filtering and pinned notices.
- **Room Reservation** — Browse available rooms and reserve a time slot. Your reservations are saved to your account.
- **QR Check-in** — Scan a QR code with your camera to register attendance at a lecture.
- **Consultations** — View professor office hours and sign up for a slot.
- **Interactive Map** — Google Maps view of the FINKI campus with labeled markers for amphitheaters, labs, offices, and more. Includes navigation to the faculty.
- **Profile** — Edit your personal information and set a profile picture.
- **Multilingual** — Full support for Macedonian and English.

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter 3.35.7 (Dart) |
| State Management | Provider |
| Navigation | go_router |
| Backend | Firebase (Auth, Firestore, Storage) |
| Maps | Google Maps Flutter + Geolocator |
| QR Scanning | mobile_scanner |
| Image Picker | image_picker |

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.35.7+
- Android Studio with Flutter and Dart plugins
- A Firebase project with Authentication (Email/Password) and Firestore enabled
- A Google Maps API key (Maps SDK for Android)

### Setup

**1. Install dependencies**
```bash
flutter pub get
```

**2. Connect Firebase**
```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=YOUR_FIREBASE_PROJECT_ID
```
This generates `lib/firebase_options.dart`.

**3. Add Google Maps API key**

In `android/app/src/main/AndroidManifest.xml`, inside the `<application>` tag:
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_GOOGLE_MAPS_API_KEY"/>
```

**4. Set Firestore rules**
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}

**5. Run the app**
```bash
flutter run
```

**6. Seed demo data**

After your first login, go to **Profile → Fill Database** to populate Firestore with demo rooms, events, schedule entries, and professors.

---

## 📂 Project Structure
lib/

├── main.dart               # Entry point

├── firebase_options.dart   # Firebase config (not in repo)

├── models/                 # Data classes with fromJson/toJson

├── services/               # Firebase CRUD operations

├── providers/              # ChangeNotifier state management

├── screens/                # 11 UI screens

├── widgets/                # Reusable custom widgets

├── router/                 # go_router configuration

├── l10n/                   # Localization strings (mk/en)

└── utils/                  # Theme and constants

## 📄 Documentation

Full technical documentation — including architecture details, component descriptions, Firebase structure, and setup instructions — is available in [`DOCUMENTATION.md`](./DOCUMENTATION.md).
