# MyDay

A personal diary app for iPhone and Android, built with Flutter and Firebase.

Write about your day, start a page from one of 54 templates or a blank page, style each page with fonts, backgrounds, a cover photo and photos inside the page, then share it as a 1080 × 1920 story to Instagram or Facebook. Sign in with Google, Facebook or Apple to back your diary up to the cloud, or keep it on your phone only.

> Status: early development. Milestones 1 to 3 (writing, customizing and templates, story sharing) are built, and milestone 4 has started with `.myday` backup files; see the roadmap below.

## Features (v1)

- **Write:** entries with a title, date, mood (1–5) and content blocks, saved automatically
- **Templates:** 24 templates in 6 groups (Everyday, Feelings, Adventures, Growth, Moments, Life) and 30 designed premium ones, plus a blank page
- **Browse:** home list, month calendar, search by word, filters by mood or month
- **Style:** page fonts, ink colour, backgrounds (colour, gradient, paper texture, photo), cover photo, photos inside the page
- **Story export:** 3 layouts, shared to Instagram Stories, Facebook Stories, the share sheet, or saved to Photos
- **Accounts and backup:** Google, Facebook and Apple sign-in, automatic cloud backup, restore on a new phone, `.myday` backup files
- **Privacy:** optional app lock (Face ID, fingerprint, device PIN). No ads, no tracking.
- **Onboarding:** welcome tour and tips on first launch

## Tech stack

- Flutter and Dart
- Riverpod (state) and go_router (navigation)
- drift (SQLite) for offline-first local storage
- Firebase Auth, Cloud Firestore and Cloud Storage for sign-in and backup

Every change is saved to the local database first. When you're signed in, a background sync queue sends changes to Firebase.

## Project structure

```
lib/
  app/        # router, theme, app shell
  core/       # database, sync, Firebase setup
  features/   # entries, editor, templates, calendar, search, story,
              # account, backup, onboarding, settings
  l10n/
assets/       # fonts, templates, illustrations
test/
integration_test/
firebase/     # security rules, emulator config
```

## Getting started

With Flutter installed:

```sh
flutter pub get
flutter run
```

Checks:

```sh
flutter analyze
flutter test
```

### Firebase rules

The cloud backup's security rules are in `firebase/` (`firestore.rules`, `storage.rules`). Their tests run on the Firebase emulators with a `demo-myday` project, so nothing touches a real Firebase project. They need Node 22 and Java 21 or newer; point `JAVA_HOME` at it if `java` is older (Homebrew's is shown):

```sh
cd firebase
npm install
JAVA_HOME=/opt/homebrew/opt/openjdk npm test
```

Secrets such as Firebase config and the Facebook client token are not kept in this repository. Copy the checked-in `.example` files and fill in your own values.

### Connecting Firebase

The app needs three Firebase settings files that are not in git: `lib/firebase_options.dart`, `ios/Runner/GoogleService-Info.plist` and `android/app/google-services.json`. Make them with the FlutterFire CLI, signed in to an account that can open the Firebase project:

```sh
dart pub global activate flutterfire_cli
cd firebase && npm install && npx firebase login && cd ..
PATH="$PATH:$HOME/.pub-cache/bin:$PWD/firebase/node_modules/.bin" \
  flutterfire configure --project=<your-project-id> --platforms=ios,android \
  --ios-bundle-id=com.jovanigarcia.myday --android-package-name=com.jovanigarcia.myday
```

For Google sign-in on iPhone, copy `ios/Flutter/GoogleSignIn.xcconfig.example` to `ios/Flutter/GoogleSignIn.xcconfig` (git-ignored) and set `GOOGLE_REVERSED_CLIENT_ID` to `REVERSED_CLIENT_ID` from `ios/Runner/GoogleService-Info.plist`. Google sign-in must be turned on under Authentication in the Firebase console.

FlutterFire needs Ruby's `xcodeproj` library for the iOS step. To try the app without Firebase, copy `lib/firebase_options.dart.example` to `lib/firebase_options.dart`; sign-in and cloud backup then won't work, and everything else does.

The app uses `firebase_core` 4.x (Firebase iOS SDK 12), which builds with Xcode 16. Version 5.x needs Xcode 26; switch to it after updating Xcode.

To publish the rules: `cd firebase && npx firebase deploy --only firestore:rules --project <your-project-id>`.

## Roadmap

1. Foundation and writing
2. Customize and templates
3. Story sharing
4. Accounts and backup
5. Tutorial, polish and release
