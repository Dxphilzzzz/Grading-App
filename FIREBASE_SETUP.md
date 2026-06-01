# Firebase Setup Guide — Student Companion App

This guide walks you through connecting the app to Firebase for **Authentication** (email/password) and **Firestore** (user profiles and todo tasks).

---

## Prerequisites

- A Google account
- Flutter SDK installed and working (`flutter doctor` passes)
- Node.js installed (for the FlutterFire CLI)

---

## Step 1 — Create a Firebase Project

1. Go to [https://console.firebase.google.com](https://console.firebase.google.com)
2. Click **Add project**
3. Enter a project name, e.g. `banzon-gradeapp`
4. Disable Google Analytics if not needed, then click **Create project**

---

## Step 2 — Enable Authentication

1. In the Firebase console, open your project
2. Go to **Build → Authentication**
3. Click **Get started**
4. Under the **Sign-in method** tab, enable **Email/Password**
5. Click **Save**

---

## Step 3 — Create Firestore Database

1. Go to **Build → Firestore Database**
2. Click **Create database**
3. Choose **Start in test mode** (you will lock it down with rules later)
4. Select your preferred region (e.g. `asia-southeast1` for Philippines) and click **Enable**

---

## Step 4 — Set Firestore Security Rules

The rules live in [`firestore.rules`](firestore.rules) at the project root (same content as below).

**Option A — Firebase Console:** Open **Firestore → Rules**, paste the contents of `firestore.rules`, and click **Publish**.

**Option B — CLI (after `firebase login`):**

```powershell
firebase deploy --only firestore:rules --project=<your-firebase-project-id>
```

Or run the bundled script in [Step 6b](#step-6b--finish-setup-on-your-machine).

---

## Step 5 — Install the FlutterFire CLI

Run this once on your machine:

```bash
dart pub global activate flutterfire_cli
```

On Windows, Pub often installs to `%LOCALAPPDATA%\Pub\Cache\bin` (not `%APPDATA%`). Add that folder to your PATH. Verify with:

```bash
flutterfire --version
```

You also need the **Firebase CLI** (required by FlutterFire):

```bash
npm install -g firebase-tools
firebase --version
```

---

## Step 6 — Register Your App and Generate Config

Inside your project folder, run:

```bash
flutterfire configure --project=<your-firebase-project-id>
```

> Replace `<your-firebase-project-id>` with the project ID shown in your Firebase console (e.g. `banzon-gradeapp-abc12`).

When prompted:
- Select **android** (and **web** if needed)
- Confirm the Android package name: `com.example.banzon_gradeapp`

This will automatically:
- Register your Android/iOS app in Firebase
- Download `google-services.json` into `android/app/`
- Generate `lib/firebase_options.dart` with your config

### Step 6b — Finish setup on your machine

After Steps 1–4 in the Firebase Console, log in and generate config in one shot:

```powershell
firebase login
.\scripts\complete_firebase_setup.ps1 -ProjectId "your-firebase-project-id"
```

Replace `your-firebase-project-id` with the ID from the Firebase console (e.g. `banzon-gradeapp-abc12`).

---

## Step 7 — Add Firebase Dependencies

Your `pubspec.yaml` already includes the required packages:

```yaml
firebase_core: ^3.13.1
firebase_auth: ^5.5.4
cloud_firestore: ^5.6.9
```

Run:

```bash
flutter pub get
```

---

## Step 8 — Android Configuration

This project uses **Kotlin DSL** Gradle files. The following is already configured:

- `android/settings.gradle.kts` — Google Services plugin `4.4.2`
- `android/app/build.gradle.kts` — `id("com.google.gms.google-services")` and `minSdk = maxOf(flutter.minSdkVersion, 21)`

If you use a fresh clone without these edits, add the plugin in `android/settings.gradle.kts`:

```kotlin
plugins {
    // ...
    id("com.google.gms.google-services") version "4.4.2" apply false
}
```

And in `android/app/build.gradle.kts`:

```kotlin
plugins {
    // ...
    id("com.google.gms.google-services")
}

android {
    defaultConfig {
        minSdk = maxOf(flutter.minSdkVersion, 21)
    }
}
```

---

## Step 9 — Initialize Firebase in main.dart

The `main.dart` file already calls:

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

This is handled automatically after you run `flutterfire configure`.

---

## Firestore Data Structure

The app uses the following collections:

### `users/{uid}`
Stores student profile data for each signed-in user.

| Field            | Type   | Example                         |
|------------------|--------|---------------------------------|
| `uid`            | String | `"abc123"`                      |
| `name`           | String | `"Juan dela Cruz"`              |
| `course`         | String | `"B.S. Information Technology"` |
| `year`           | String | `"3rd Year"`                    |
| `profileImageUrl`| String | `""`                            |
| `createdAt`      | Timestamp | server timestamp             |

### `tasks/{taskId}`
Stores todo tasks. Each task is scoped to a user via `userId`.

| Field      | Type      | Example                  |
|------------|-----------|--------------------------|
| `id`       | String    | UUID v4                  |
| `userId`   | String    | Firebase Auth UID        |
| `title`    | String    | `"Study for midterms"`   |
| `dueDate`  | Timestamp | Firestore Timestamp      |
| `status`   | String    | `"incomplete"`           |
| `createdAt`| Timestamp | server timestamp         |

---

## Step 10 — Test the Integration

1. Run the app: `flutter run`
2. Create a new account using the signup form
3. Verify in **Firebase Console → Authentication** that the user appears
4. Verify in **Firestore → users** collection that the profile document was created
5. Add a task and verify it appears in **Firestore → tasks** collection

---

## Troubleshooting

| Problem | Solution |
|---|---|
| `google-services.json` not found | Re-run `flutterfire configure` |
| `PigeonChannelCodec` / Kotlin error on Android | Set `minSdkVersion 21` in `android/app/build.gradle` |
| `FirebaseException: permission-denied` | Check Firestore Security Rules are published correctly |
| App crashes on launch | Ensure `Firebase.initializeApp()` is awaited before `runApp()` |
| FlutterFire CLI not found | Add `%LOCALAPPDATA%\Pub\Cache\bin` to your PATH |
| `Firebase CLI is required` | Run `npm install -g firebase-tools`, then `firebase login` |
