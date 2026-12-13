# BorrowBox Frontend

Flutter application for student equipment borrowing using Material Design 3, `Provider` state management, `flutter_dotenv` environment configuration, and integration with the BorrowBox ASP.NET Core backend API.

## Technology Stack

- **Framework**: Flutter (Dart SDK `>=3.5.0 <4.0.0`)
- **UI**: Material Design 3 (`useMaterial3: true`, seed `#35685E`)
- **State Management**: `provider: ^6.1.2` (`ChangeNotifier`)
- **HTTP Client**: `http: ^1.2.2`
- **Local Storage**: `shared_preferences: ^2.3.2`
- **Environment Config**: `flutter_dotenv: ^5.1.0`
- **Image Upload**: `image_picker: ^1.1.2` + `http_parser: ^4.0.2`
- **Platforms**: Android (configured in `android/`); Web configuration code (`kIsWeb`, `API_BASE_URL_WEB`, `run_chrome.bat`) is included, though `frontend/web/` is not yet scaffolded

## Application Architecture

### State Management

- **`AuthProvider`** (`lib/state/auth_provider.dart`): Manages authentication state, user session, and token persistence via `SharedPreferences` (`borrowbox.token`, `borrowbox.user`).
- Restores the session on app launch via `restoreSession()` calling `GET /api/auth/me`.
- Exposes `user`, `isRestoringSession`, `isAuthenticated`, `lastError`, `login()`, `register()`, `logout()`, and `markExpired()`.

### API Integration

- **`ApiClient`** (`lib/services/api_service.dart`): Low-level REST client adding `Authorization: Bearer <token>` and parsing JSON responses/errors.
- **`BorrowBoxApi`** (`lib/services/api_service.dart`): Typed methods for auth, items, multipart image uploads, and bookings.
- **`ConfigService`** (`lib/services/config_service.dart`): Selects the backend base URL at runtime from `.env` and `--dart-define` platform flags.

### Navigation

- **`BorrowBoxApp`** (`lib/main.dart`): Displays a loading indicator while `auth.isRestoringSession` is true, then renders `WelcomeScreen(loggedIn: auth.isAuthenticated)` (which immediately shows `AppShell` when logged in).
- **`AppShell`** (`lib/screens/shell.dart`): `IndexedStack` + `NavigationBar` with 4 tabs (`Explore`, `Bookings`, `My Items`, `Profile`).
- Imperative Material navigation using `Navigator.push`, `Navigator.pushReplacement`, and `Navigator.pushAndRemoveUntil` with `MaterialPageRoute`.

## Project Structure

```text
frontend/
├── lib/
│   ├── main.dart                          # Loads .env, initializes AuthProvider
│   ├── models/
│   │   └── models.dart                    # User, Item, Booking, ApiException
│   ├── services/
│   │   ├── api_service.dart               # ApiClient + BorrowBoxApi
│   │   └── config_service.dart            # Platform-aware API base URL config
│   ├── state/
│   │   ├── auth_provider.dart             # Authentication state & persistence
│   │   └── theme.dart                     # BorrowBoxTheme (Material 3)
│   ├── screens/                           # 12 screen/shell modules
│   │   ├── welcome_screen.dart            # Landing screen & navigation helpers
│   │   ├── login_screen.dart              # Login form
│   │   ├── signup_screen.dart             # Registration form
│   │   ├── shell.dart                     # 4-tab bottom navigation scaffold
│   │   ├── explore_screen.dart            # Browse & search active listings
│   │   ├── item_details_screen.dart       # Listing details + borrow CTA
│   │   ├── request_booking_screen.dart    # Date picker & booking request form
│   │   ├── items_screen.dart              # My Items list + active switch
│   │   ├── item_form_screen.dart          # Create/edit listing + image picker
│   │   ├── bookings_screen.dart           # Bookings tabs (My requests / Incoming)
│   │   ├── booking_details_screen.dart    # Booking details & lifecycle actions
│   │   └── profile_screen.dart            # Account summary & logout
│   └── widgets/
│       └── common.dart                    # BookingStatusChip, ItemCard, EmptyState, ErrorState
├── android/
│   ├── app/
│   │   ├── build.gradle                   # applicationId, SDK props, debug release signing
│   │   └── src/main/
│   │       ├── AndroidManifest.xml        # INTERNET permission & networkSecurityConfig
│   │       └── res/xml/network_security_config.xml
│   ├── build.gradle                       # Repository & buildDir setup
│   ├── settings.gradle                    # AGP 9.1.1, Kotlin 2.2.21
│   ├── gradle.properties
│   └── gradle/wrapper/gradle-wrapper.properties # Gradle 9.3.1
├── .env.example                           # Environment variable template
├── pubspec.yaml                           # Dependencies & .env asset declaration
├── analysis_options.yaml                  # flutter_lints + strict rules
├── run_chrome.bat                         # Windows helper: Chrome
├── run_android_emulator.bat               # Windows helper: Android emulator
└── run_android_device.bat                 # Windows helper: physical Android device
```

## Installation & Setup

### Prerequisites

- Flutter SDK `3.24+` (Dart `>=3.5.0 <4.0.0`)
- Android SDK & Java `17+` (for Android builds)
- Google Chrome (for Flutter Web)

### Setup

1. Navigate to `frontend/`:

   ```bash
   cd frontend
   ```

2. Install dependencies:

   ```bash
   flutter pub get
   ```

3. Create `frontend/.env` from the template (`pubspec.yaml` bundles `.env` as an asset loaded at startup by `flutter_dotenv`):

   ```bash
   cp .env.example .env
   ```

## Environment Configuration

`frontend/.env` defines the API base URLs read by `ConfigService` (`lib/services/config_service.dart`):

```env
API_BASE_URL_WEB=http://localhost:5080
API_BASE_URL_ANDROID_EMULATOR=http://10.0.2.2:5080
API_BASE_URL_ANDROID_DEVICE=http://192.168.1.100:5080
```

Platform selection rules in `ConfigService.apiBaseUrl`:
- **Web (`kIsWeb`)**: reads `API_BASE_URL_WEB` (fallback `http://localhost:5080`).
- **Android Emulator** (`--dart-define=USE_ANDROID_EMULATOR=true`): reads `API_BASE_URL_ANDROID_EMULATOR` (fallback `http://10.0.2.2:5080`).
- **Android Physical Device** (default on Android): reads `API_BASE_URL_ANDROID_DEVICE` (update to your host machine's LAN IP via `ipconfig` / `ifconfig`).
- **iOS Simulator** (`--dart-define=USE_IOS_SIMULATOR=true`): reads `API_BASE_URL_WEB` (fallback `http://localhost:5080`).
- **iOS Physical Device** (default on iOS): reads `API_BASE_URL_ANDROID_DEVICE`.

## Running the Frontend

### Android (Configured Platform)

```bash
cd frontend

# Android Emulator
flutter run --dart-define=USE_ANDROID_EMULATOR=true

# Physical Android Device (same Wi-Fi network as backend, port 5080 open)
flutter run
```

On Windows, `run_android_emulator.bat` and `run_android_device.bat` wrap the Android commands.

### Chrome / Web (Optional — Requires Web Platform Scaffolding)

`frontend/web/` is not currently generated in the repository (`flutter build web` reports that the project is not configured for Web). To enable Chrome / Web builds:

```bash
cd frontend
flutter create . --platforms web
flutter run -d chrome
```

On Windows, `run_chrome.bat` wraps `flutter run -d chrome` once Web support is added.

## Application Features

- **Authentication:** Sign up (`fullName`, `email`, `password`, `confirmPassword`), log in, auto-restore session on startup, and log out.
- **Explore & Search:** Grid view of active listings (`GridView.builder` + `ItemCard`), debounced (`350ms`) search by title, pull-to-refresh, and item details (`ItemDetailsScreen`).
- **My Items:** List of own listings (`ListView.separated`) with active/inactive toggle switch, plus create/edit listing (`ItemFormScreen`) supporting gallery image picking (`image_picker`), preview, upload to Cloudinary via `POST /api/items/upload-image`, image replacement, and image removal.
- **Bookings:** Two tabs (`My requests` and `Incoming`), inclusive date picker (`RequestBookingScreen`) with client-side estimate (authoritative total calculated by the backend), and owner/borrower lifecycle actions in `BookingDetailsScreen` (`approve`, `reject`, `pickup`, `return`, `cancel`).
- **Profile:** Displays user full name, email, student account card, membership year (`Member since <year>`), and log out button.

## Testing & Quality Checks

### Static Analysis

```bash
cd frontend
flutter analyze
```

### Code Formatting

```bash
cd frontend
dart format lib/
```

*(Note: there is currently no `frontend/test/` directory; test coverage resides in `backend/BorrowBox.Tests`.)*

## Build & Deployment

### Web Build (After Scaffolding `web/`)

`frontend/web/` is not included by default; run `flutter create . --platforms web` first if you need a Web build:

```bash
cd frontend
flutter create . --platforms web
flutter build web --release
```

Output directory: `build/web/`

### Android APK Build

```bash
cd frontend
flutter build apk --release
```

Output file: `build/app/outputs/flutter-apk/app-release.apk`

### Android Configuration Details

- **`android/app/src/main/AndroidManifest.xml`:** Declares `android.permission.INTERNET` and `android:networkSecurityConfig="@xml/network_security_config"`.
- **`android/app/src/main/res/xml/network_security_config.xml`:** Permits cleartext HTTP for local development domains (`localhost`, `10.0.2.2`, `192.168.1.9`, `192.168.0.0`, `192.168.1.0`, `10.0.0.0`). Use HTTPS in production.
- **`android/app/build.gradle`:** Sets `namespace = "edu.campus.borrowbox_app"`, `applicationId = "edu.campus.borrowbox_app"`, and uses `flutter.compileSdkVersion`, `flutter.minSdkVersion`, `flutter.targetSdkVersion` (release currently signs with debug keys for local testing).
- **`android/settings.gradle`:** Android Gradle Plugin `9.1.1`, Kotlin `2.2.21`.
- **`android/gradle/wrapper/gradle-wrapper.properties`:** Gradle `9.3.1`.

## Troubleshooting

- **`Network error: Unable to connect to the server`:** Confirm the backend is running on port `5080`. On a physical Android device, verify `API_BASE_URL_ANDROID_DEVICE` in `frontend/.env` matches your host's LAN IP, both devices are on the same Wi-Fi, and port `5080` is allowed through the firewall.
- **Missing `.env` asset error on build/run:** Copy `frontend/.env.example` to `frontend/.env` before running `flutter run` or `flutter build`.
- **Image upload fails:** Verify the backend has valid `Cloudinary__CloudName`, `Cloudinary__ApiKey`, and `Cloudinary__ApiSecret` credentials configured and the image is JPEG, PNG, or WebP (`<= 5 MB`).

## Dependencies (`pubspec.yaml`)

- `http: ^1.2.2`
- `shared_preferences: ^2.3.2`
- `intl: ^0.19.0`
- `provider: ^6.1.2`
- `cupertino_icons: ^1.0.8`
- `flutter_dotenv: ^5.1.0`
- `image_picker: ^1.1.2`
- `http_parser: ^4.0.2`
- Dev: `flutter_lints: ^5.0.0`

## Additional Documentation

- [Root README](../README.md) — Project overview and quick start
- [docs/SETUP.md](../docs/SETUP.md) — Detailed setup walkthrough (including Cloudinary image uploads)
- [docs/API.md](../docs/API.md) — Backend API reference
- [BORROWBOX_SRS_MVP.md](../BORROWBOX_SRS_MVP.md) — Requirements specification
