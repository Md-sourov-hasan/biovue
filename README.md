# Flutter GetX Boilerplate Template

A **robust Flutter GetX boilerplate** for rapid project setup with a reusable architecture.  
This template provides a clean, scalable structure for Flutter apps using **GetX** for state management, routing, and dependency injection.

---

## 🔹 Purpose

This boilerplate was created to:

- Reduce repetitive setup for new Flutter projects
- Maintain a consistent folder structure across projects
- Include **common folders and utilities** (`core/`, `feature/`, `routes/`) out-of-the-box
- Provide **cross-platform setup scripts** for automatic project customization
- Ensure **unique app names, Android package IDs, and iOS bundle identifiers** for each project

---

## 🔹 Features

- **Fully structured `lib/` folder** with:
  - `core/` (bindings, utils, services, models, common utilities)
  - `feature/` (sample authentication folder)
  - `routes/` (centralized routing)
  - `main.dart` & `app.dart` with **ScreenUtil** and **GetMaterialApp**
- **Theme support** (`AppTheme.lightTheme` / `darkTheme`)
- **ControllerBinder** for global dependency injection
- **Cross-platform setup scripts**:
  - `setup.sh` → Mac/Linux
  - `setup.ps1` → Windows
- Placeholder `LoginScreen` as a starting point

---

## 🔹 Prerequisites

- [Flutter SDK](https://flutter.dev/docs/get-started/install) installed and added to PATH
- Git installed
- Recommended: IDE like Android Studio, VSCode, or IntelliJ
- On Windows: run PowerShell as Administrator if required

---

## 🔹 Getting Started

### 1. Create a New Project from the Template

1. Go to the [boilerplate GitHub repo](https://github.com/MdMaruf-22/flutter_boilerplate)
2. Click **Use this template → Create a new repository**
3. Provide a **repository name** (e.g., `shop_app`)
4. Choose Public or Private
5. Click **Create repository from template**

---

### 2. Clone the Repository Locally

```bash
git clone https://github.com/MdMaruf-22/flutter_boilerplate.git
cd shop_app
```

Replace `YOUR_USERNAME` and `shop_app` with your GitHub username and project name.

### 3. Run the Setup Script

**Mac/Linux:**

```bash
chmod +x setup.sh  # only first time
./setup.sh
```

**Windows (PowerShell):**

```powershell
.\setup.ps1
```

The script will prompt for:

- **Project Name** (e.g., `shop_app`)
- **Client Name** (e.g., `acme`)

The script will automatically:

- Replace `__APP_NAME__` in `pubspec.yaml` and `app.dart`
- Generate native folders (`android/`, `ios/`, `web/`) using `flutter create .`
- Update Android package ID → `com.clientname.projectname`
- Update iOS bundle ID → `com.clientname.projectname`
- Run `flutter pub get`
### 4. Create you flutter project 

```bash
flutter create .
```
### 5. Copy this package name into your newly created pubsec.yaml

  ```bash
  http: ^1.5.0
  logger: ^2.6.1
  url_launcher: ^6.3.2
  flutter_screenutil: ^5.9.3
  google_fonts: ^6.3.1
  shared_preferences: ^2.5.3
  get: ^4.7.2
  web_socket_channel: ^3.0.3
  intl: ^0.20.2
```

### 6. Run Your Flutter App

```bash
flutter run
```

You now have a fully functional Flutter project with GetX boilerplate ready for development.

---

## 🔹 Folder Structure

```bash
lib/
├─ main.dart
├─ app.dart
├─ routes/
│  └─ app_routes.dart
├─ core/
│  ├─ bindings/
│  ├─ common/
│  ├─ localization/
│  ├─ models/
│  ├─ services/
│  └─ utils/
└─ feature/
   └─ authentication/
      └─ presentation/screens/login_screen.dart
```

---


## 🔹 Notes

- You can clone and create projects anywhere on your local machine.
- Each new project gets unique bundle IDs, allowing multiple apps on the same device.
- Keep the boilerplate repo updated with improvements; use it for all new projects.
- Scripts are cross-platform: Mac/Linux and Windows.
# biovue-

## Fitbit live sync

The user dashboard Fitbit card now uses real OAuth and Fitbit API data instead
of static seed values.

### Environment

Create `.env` from `.env.example` and set:

```bash
FITBIT_CLIENT_ID=your_fitbit_client_id
FITBIT_CLIENT_SECRET=your_fitbit_client_secret
FITBIT_REDIRECT_URI=https://api.biovuedigitalwellness.com/api/v1/fitbit/callback
FITBIT_SCOPE=activity sleep heartrate profile
FITBIT_SYNC_INTERVAL_SECONDS=300
```

Fitbit base URLs and endpoint builders live in `ApiEndpoints`; `.env` only holds
client credentials and runtime options.

### Flow

1. User taps `Connect Fitbit` from the dashboard log-data sheet.
2. The app opens a Fitbit OAuth WebView and watches for the configured redirect
   URL.
3. When Fitbit redirects back with `code`, the app exchanges it for access and
   refresh tokens.
4. The app fetches live Fitbit steps, sleep, heart-rate, and device sync data.
5. Tokens are refreshed automatically before expiry.
6. While the dashboard controller is alive, Fitbit data refreshes every
   `FITBIT_SYNC_INTERVAL_SECONDS` seconds.

### Data sources

- Steps: `/1/user/{userId}/activities/steps/date/today/1d.json`
- Sleep: `/1.2/user/{userId}/sleep/date/today.json`
- Resting heart rate: `/1/user/{userId}/activities/heart/date/today/1d.json`
- Device sync label: `/1/user/{userId}/devices.json`

### Production note

This implementation keeps the current Flutter-only integration working, but a
mobile app is not a safe place for an OAuth client secret. For production, move
the authorization-code exchange, refresh-token storage, and revoke call to the
Biovue backend, then let Flutter call authenticated Biovue endpoints for the
latest Fitbit metrics.
