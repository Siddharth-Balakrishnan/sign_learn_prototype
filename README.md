# Sign Learn Prototype

A Flutter application for learning sign language (with starter content focused on Indian Sign Language), featuring structured lessons, YouTube-based video tutorials, Firebase-backed progress tracking, gamification (XP, streaks, levels), and an on-device ONNX camera sign-detector prototype.

## Features

- **Authentication & Onboarding**
  - Email/Password sign-up and login via **Firebase Auth**
  - **Google Sign-In** and **Apple Sign-In** support
  - Automatic user profile syncing to Cloud Firestore
  - Onboarding flow with dark glassmorphic styling
- **Dashboard & Learning Roadmap**
  - Personalized greeting with real-time user stats (`totalPoints`, `streak`, `lessonsCompleted`)
  - **Sign of the Day** spotlight card and daily **Pro Tip** section
  - Staggered **Learning Roadmap** tracking node progression from Firestore
  - Horizontal lesson preview carousel with quick-launch dialogs
- **Lessons & Discovery**
  - **All Lessons** screen with live search and category filter chips (`All`, `Beginner`, `Intermediate`, `Advanced`, `Favorites`)
  - Step-by-step **Lesson Page** loaded dynamically from Firestore (`lesson_content`)
  - Lesson completion awards **+100 XP** and persists to the user's profile
- **Video Lessons**
  - Streamed from Firestore (`videos` collection) with built-in cloud sync/seeding button
  - Embedded **YouTube Player** (`youtube_player_flutter`) with captions enabled
  - Watched status tracking awarding **+20 XP** per completed video
- **Sign Detector (Quick Translate)**
  - Live camera preview with scanning frame overlay
  - Loads an on-device **ONNX** model (`assets/ai/model/best.onnx`) via `onnxruntime`
  - Status indicator showing model initialization state
- **Profile & Gamification**
  - Displays user progress, XP, completed lessons, and level tiers:
    - **Level 1 Explorer** (< 500 XP)
    - **Level 2 Apprentice** (500–1499 XP)
    - **Level 3 Master** (1500+ XP)
  - Sign-out support
- **Modern Dark UI**
  - Custom Material 3 dark theme (`AppTheme.darkTheme`) with **Poppins** typography
  - Slate/indigo/cyan gradient palette and frosted glassmorphic bottom navigation bar (`BackdropFilter`)
  - Entrance and list animations using `animate_do` and `flutter_staggered_animations`

## Tech Stack

| Layer | Technology / Package |
|---|---|
| Framework | Flutter (Dart SDK `^3.5.0`) |
| Backend & Auth | `firebase_core`, `firebase_auth`, `cloud_firestore` |
| Social Auth | `google_sign_in`, `the_apple_sign_in` |
| Video Playback | `youtube_player_flutter` |
| Camera & AI | `camera`, `onnxruntime` (`best.onnx`) |
| UI & Animations | `fluentui_system_icons`, `cupertino_icons`, `animate_do`, `flutter_staggered_animations` |
| Icons & Assets | `flutter_launcher_icons`, custom **Poppins** font family |

## Project Structure

```text
sign_learn_prototype/
├── assets/
│   ├── ai/model/
│   │   └── best.onnx              # On-device ONNX sign detection model
│   ├── fonts/poppins/             # Poppins font weights & italics
│   ├── icon/                      # App launcher icon assets
│   ├── images/                    # UI images (incl. sign_of_the_day.png)
│   └── jsonFile/
│       ├── lesson_data.json       # Seed data for lesson groups
│       └── videolist.json         # Seed data for ISL video lessons
├── lib/
│   ├── authentication/            # Auth gate, login, sign-up & success screens
│   ├── bottom_bar/                # Frosted glass bottom navigation bar
│   ├── pages/
│   │   ├── dashboard/             # Main dashboard & learning roadmap
│   │   ├── education/             # Quick translate prototype screen
│   │   ├── lessons/               # All lessons grid with search & filters
│   │   ├── profile/               # User profile, level & sign-out
│   │   ├── start_up/              # Onboarding / start-up screens
│   │   ├── translate/quick_translate/ # Live camera & ONNX sign detector
│   │   └── videoPages/            # Video section screen
│   ├── services/
│   │   ├── auth.dart              # Google & Apple sign-in helpers
│   │   ├── data_loader.dart       # Local JSON loader helper
│   │   └── database.dart          # Firestore CRUD, XP, streaks & seeding
│   ├── theme/
│   │   └── app_theme.dart         # AppColors, gradients & dark ThemeData
│   ├── VideoDataModel.dart        # Video model for Firestore serialization
│   ├── VideoList.dart             # Video lessons list & cloud sync trigger
│   ├── YTVideoPlayerPage.dart     # YouTube player & watched tracking
│   ├── lesson_page.dart           # Dynamic lesson detail & completion view
│   └── main.dart                  # Firebase/camera init & named routes
├── test/
│   └── widget_test.dart
└── pubspec.yaml
```

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) compatible with Dart `^3.5.0`
- Android Studio / Xcode for running on emulators or physical devices
- A Firebase project configured for Authentication and Cloud Firestore

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/Siddharth-Balakrishnan/sign_learn_prototype.git
   cd sign_learn_prototype
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**
   - Ensure your Firebase project has **Email/Password** (and optionally **Google** / **Apple**) sign-in enabled.
   - Create a **Cloud Firestore** database with collections used by the app: `users`, `videos`, `lessons`, and `lesson_content`.
   - Place your platform config files in place (e.g., `android/app/src/debug/google-services.json` or `android/app/google-services.json` for Android, and `GoogleService-Info.plist` for iOS).

4. **Run the app**
   ```bash
   flutter run
   ```
   > **Note:** Testing the **Sign Detector** camera preview requires a physical device (or an emulator configured with a virtual camera).

5. **Seed initial Firestore data**
   - Open the **Video Lessons** tab in the app and tap the **sync icon** in the top-right corner.
   - This runs `DatabaseService.uploadInitialData()`, which uploads `assets/jsonFile/videolist.json`, `assets/jsonFile/lesson_data.json`, and sample `lesson_content` documents to Firestore.

## App Routes

| Route | Screen |
|---|---|
| `/` (home) | `AuthPage` (routes based on auth state) |
| `/startpage3` | `StartPage3` |
| `/loginpage` | `LoginPage` |
| `/signuppage` | `SignUpPage` |
| `/signupsuccess` | `SignUpSuccess` |
| `/dashboard` | `Dashboard` |
| `/videolist` | `VideoList` |
| `/quicktranslate` | `SignDetectionPage` |
| `/profile` | `ProfileTest` |
| `/allLessons` | `AllLessonsPage` |
| `/languageEssentials` | `VideoList` |
| `/communicationBasics` | `LessonPage` (`Communication Basics`) |
| `/signLanguagePractices` | `LessonPage` (`Sign Language Practices`) |
| `/talkBack` | `LessonPage` (`Talk-back`) |
| `/demo` | `LessonPage` (`Demo`) |

## Prototype Notes

- **ONNX Inference:** `SignDetectionPage` initializes `assets/ai/model/best.onnx` and captures frames with the camera controller, but post-capture tensor preprocessing and inference output mapping inside `detectSign()` are not yet implemented.
- **Seed Video Data:** `assets/jsonFile/videolist.json` contains starter entries for Indian Sign Language Numbers 1–13 (entries 4–13 currently reuse the same placeholder YouTube URL).
- **Android Release Signing:** `android/app/build.gradle` currently uses the debug signing configuration for release builds; replace it before publishing.
