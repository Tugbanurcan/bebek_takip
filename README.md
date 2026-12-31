<div align="center">
  <img src="assets/images/babyLogo.png" width="112" alt="Bebek Takip logo">
  <h1>Bebek Takip</h1>
  <p>A Turkish-language Flutter app for tracking infant growth, milestones and care.</p>
  <p>
    <img alt="Flutter" src="https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white">
    <img alt="Dart" src="https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white">
    <img alt="Firebase" src="https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=222">
    <img alt="Portfolio project" src="https://img.shields.io/badge/status-portfolio_project-397969">
  </p>
</div>

## What parents can do

A parent can select a child’s profile, enter measurements after a checkup and open a chart to see how those measurements have changed over time. Each child has a separate history.

| Area | Features |
| --- | --- |
| Growth | Record weight, length and head circumference, then review charts and detailed reports |
| Development | Track milestones by age |
| Care | Keep vaccination records, log temperatures and manage appointments |
| Profiles | Create an account with email and password and manage multiple children |

## How the growth charts work

The app bundles [WHO growth reference tables](assets/who) as JSON assets. The [Dart data model](lib/services/zscore_manager.dart) reads the median and the reference values two standard deviations above and below it for each month. The [charts screen](lib/charts_tab.dart) reads the selected child’s health records from Firestore in chronological order.

The reference tables are loaded locally. Firebase Authentication handles sign-in, and Cloud Firestore stores user records.

## Run locally on Android

Use a Flutter SDK with Dart 3.9.2 or a compatible newer 3.x version, an Android device or emulator, and the Firebase and FlutterFire CLIs.

1. Clone the repository and install dependencies.

   ```sh
   git clone https://github.com/Tugbanurcan/bebek_takip.git
   cd bebek_takip
   flutter pub get
   ```

2. In your own Firebase project, enable Email/Password sign-in and create a Cloud Firestore database. Configure access rules that limit users to their own records. This repository does not deploy Firestore rules.

3. Sign in and generate the local Firebase configuration. The Android application ID is `com.example.bebek_takip`.

   ```sh
   firebase login
   flutterfire configure --platforms=android
   ```

4. Create `secrets.json` in the project root with your own development key.

   ```json
   {
     "GEMINI_API_KEY": "YOUR_DEVELOPMENT_KEY"
   }
   ```

5. Launch the app.

   ```sh
   flutter run --dart-define-from-file=secrets.json
   ```

## Privacy and development status

> **Use fictional data only.** The experimental [Gemini chat](lib/ai_chat_page.dart) sends the question, the child’s name and context from saved records to Gemini. This prototype is for demonstration only and should not be used for medical advice.

Git ignores the local secrets file and Firebase configuration. A key passed at build time can still be extracted from a distributed app. Before distributing a build, disable the chat or redesign it with server-side key management and a privacy review.

## Explore the code

- [Dashboard](lib/baby_dashboard_screen.dart) — entry point for a child’s records
- [Growth report](lib/detailed_growth_report.dart) — detailed measurement review
- [Milestone data](lib/data/milestone_data.dart) — age-based development content
- [Vaccination calendar](lib/vaccine_calendar_screen.dart) — vaccination tracking

