# Darb App 🚗

**Darb** (درب) is a bilingual, Arabic-first ride-hailing mobile app for riders,
built with Flutter and powered by Supabase. It covers the full rider journey —
authentication, booking a ride on a live map, tracking the driver in real time,
in-ride chat, rating the trip, and managing a profile.

<p>
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white">
  <img alt="Dart" src="https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white">
  <img alt="Supabase" src="https://img.shields.io/badge/Backend-Supabase-3ECF8E?logo=supabase&logoColor=white">
  <img alt="Platforms" src="https://img.shields.io/badge/Platforms-Android%20%7C%20iOS-lightgrey">
  <img alt="License: MIT" src="https://img.shields.io/badge/License-MIT-yellow.svg">
</p>

---

## ✨ Features

- **Authentication** — email/phone login, registration, forgot password, OTP
  verification, and password reset (Supabase Auth).
- **Ride booking** — search places (Nominatim geocoding), pick locations on an
  interactive map, and confirm pickup/destination with fare estimation.
- **Live ride tracking** — real-time driver position and ride status via Supabase
  Realtime, with an ETA countdown and map view.
- **In-ride chat** — quick messages and messaging between rider and driver.
- **Trip completion & ratings** — rate the driver after each trip.
- **Notifications** — in-app notification feed.
- **Profile** — view and edit profile, upload an avatar, and change password.
- **Bilingual (ar / en)** — Arabic is the default locale with full RTL support;
  English is fully supported and switchable in-app.

---

## 🧱 Architecture

Darb follows a **feature-first clean architecture**. Each feature under
`lib/features/<domain>/` is organized into `data/` and `presentation/` layers and
owns its models, repository interface + implementation, cubit, and screens.

- **State management** — [flutter_bloc](https://pub.dev/packages/flutter_bloc)
  (Cubit pattern); one source of truth per screen, wired via `BlocProvider` in the
  router.
- **Error handling** — [dartz](https://pub.dev/packages/dartz) `Either<Failure, T>`.
  Exceptions are caught only at the data-layer boundary and converted to typed
  `Failure` subclasses.
- **Navigation** — [go_router](https://pub.dev/packages/go_router) with named routes
  and typed `extra` arguments.
- **Backend** — [Supabase](https://supabase.com) for auth, PostgreSQL, realtime, and
  storage.
- **Responsive UI** — [flutter_screenutil](https://pub.dev/packages/flutter_screenutil)
  (design size 390 × 844).

The project's design principles are documented in
[`.specify/memory/constitution.md`](.specify/memory/constitution.md).

---

## 🛠️ Tech Stack

| Concern            | Package(s)                                                        |
| ------------------ | ----------------------------------------------------------------- |
| Backend / Auth     | `supabase_flutter`                                                |
| State management   | `flutter_bloc`                                                    |
| Navigation         | `go_router`                                                       |
| Functional errors  | `dartz`                                                            |
| Config / secrets   | `flutter_dotenv`                                                   |
| Maps & location    | `flutter_map`, `latlong2`, `geolocator`, `http` (Nominatim)       |
| Localization       | `flutter_localizations`, `intl`                                   |
| Responsive sizing  | `flutter_screenutil`                                              |
| Local storage      | `shared_preferences`                                              |
| Media              | `image_picker`                                                    |
| Splash             | `flutter_native_splash`                                           |

---

## 📁 Project Structure

```
lib/
├── core/                     # Shared, cross-feature building blocks
│   ├── cache/                # SharedPreferences helper
│   ├── constants/            # Colors, icons, images, strings
│   ├── errors/               # Failure + exception → Failure mappers
│   ├── localization/         # AppLocalizations delegate
│   ├── routes/               # go_router config, route names & paths
│   ├── services/             # Location / geocoding service
│   ├── theme/                # Themes and text styles
│   └── widgets/              # Reusable widgets (buttons, fields, nav bar)
├── features/                 # Feature-first modules
│   ├── auth/                 # data / presentation (login, register, OTP, reset)
│   ├── chat/
│   ├── location/
│   ├── notifications/
│   ├── payments/
│   ├── profile/
│   ├── ratings/
│   ├── rides/                # home, confirmation, active ride, history
│   └── splash/
└── main.dart                 # App entry point
```

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart 3.x)
- A [Supabase](https://supabase.com) project
- Android SDK / Xcode for the target platform(s)

### 1. Clone & install dependencies

```bash
git clone https://github.com/mohefny25/Darb-app.git
cd Darb-app
flutter pub get
```

### 2. Configure environment

Create a `.env` file in the project root (it is git-ignored — never commit it):

```env
Supabase_URL=https://your-project-ref.supabase.co
Supabase_anonKey=your-supabase-anon-or-publishable-key
```

### 3. Set up the Supabase backend

Run the SQL scripts below in the **Supabase → SQL Editor**, in this order:

1. `supabase_setup.sql` — tables, columns, and policies
2. `supabase_grants.sql` — role grants
3. `supabase_storage.sql` — avatar storage bucket
4. `supabase_backfill_trigger.sql` — backfill + new-user trigger

### 4. Run the app

```bash
flutter run
```

---

## 🌍 Localization

Arabic (`ar`) is the default locale with full RTL layout; English (`en`) is fully
supported. All user-facing strings are defined through the `AppLocalizations`
delegate, and the active language is persisted locally between launches.

---

## 📄 License

Distributed under the MIT License. See [`LICENSE`](LICENSE) for details.

---

## 👤 Author

**Mohammed Hefny** — [@mohefny25](https://github.com/mohefny25)

Project repository: <https://github.com/mohefny25/Darb-app>
