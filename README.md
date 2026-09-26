# Budget Tracker

My first complete Flutter project.

I often find myself losing track of my expenses and not being consistent enough with filling out my expenses spreadsheet because of the tediousness. So I made this app to make it easier to add expenses across multiple devices.

The app reads and writes data to a live Google Spreadsheet through the Google Sheets API, using it as a real-time cloud database. Expenses are shown in an interactive dashboard with list management and date filtering, and savings goals track progress toward things I want to save for.

## Features

- **Expenses:** add, categorize, and delete expenses; the dashboard shows a running total.
- **Date filtering:** narrow the expense list and total to a date range.
- **Custom categories:** start with Groceries, Clothes, and Leisure, and add your own. Categories found in the sheet are loaded automatically.
- **Savings goals:** set a target amount and deadline, add funds over time, and see a progress bar.
- **Cloud sync:** every change is written to Google Sheets, so the same data is available on every device.

## Architecture

```
lib/
├── main.dart                   App entry point: connects to Sheets, then starts the UI
├── models/
│   ├── expense.dart            Expense data class
│   └── goal.dart               Goal data class (+ progress percentage)
├── providers/
│   └── budget_provider.dart    App state (ChangeNotifier): lists, filters, totals
├── screens/
│   └── dashboard.dart          Main screen
├── services/
│   ├── sheets_api.dart         All Google Sheets reads and writes
│   ├── secrets.dart            Your credentials (git-ignored, you create this)
│   └── secrets.examle.dart     Template for secrets.dart
└── widgets/
    ├── add_expense_form.dart
    ├── add_goal_form.dart
    └── goal_card.dart
```

Data flows in one direction through three layers:

```
Widgets (UI)  ──calls──▶  BudgetProvider (state)  ──calls──▶  SheetsAPI (Google Sheets)
      ▲                          │
      └──── notifyListeners() ───┘
```

- **`SheetsAPI`** is the only code that talks to Google. It uses the [`gsheets`](https://pub.dev/packages/gsheets) package with a service account, and converts spreadsheet rows to and from `Expense` and `Goal` objects.
- **`BudgetProvider`** holds the in-memory lists and all derived values (filtered expenses, totals). It uses the [`provider`](https://pub.dev/packages/provider) package so every widget that watches it rebuilds when data changes.
- **Optimistic updates:** when you add or delete an item, the provider updates the UI immediately and then syncs to Google Sheets in the background, so the app never waits on the network.
- **Startup:** `main()` awaits `SheetsAPI.init()` to open the spreadsheet, then creates the provider, which loads expenses and goals.

## Setup

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `^3.11.3`)
- A Google account and a [Google Cloud](https://console.cloud.google.com/) project
- For Android: Android Studio (its bundled JDK 21 is used for Gradle builds)

### 1. Create a Google service account

1. In Google Cloud Console, create a project (or select an existing one).
2. Go to **APIs & Services → Library** and enable the **Google Sheets API**.
3. Go to **IAM & Admin → Service Accounts**, create a service account, then open it and choose **Keys → Add key → Create new key → JSON**. A `.json` file downloads.
4. Copy the service account's `client_email` from that file (it ends in `iam.gserviceaccount.com`).

### 2. Prepare the spreadsheet

1. Create a Google Sheet and **share it with the service account's email as an Editor**.
2. Add two worksheet tabs named exactly `expenses` and `goals` (lowercase).
3. Put these headers in row 1 of each tab. The app matches columns by these names, so spelling and order matter:

   | Tab        | A    | B          | C              | D               | E          |
   |------------|------|------------|----------------|-----------------|------------|
   | `expenses` | `id` | `category` | `title`        | `amount`        | `date`     |
   | `goals`    | `id` | `title`    | `targetAmount` | `currentAmount` | `deadline` |

4. Copy the spreadsheet ID from its URL: `docs.google.com/spreadsheets/d/<SPREADSHEET_ID>/edit`.

### 3. Add your credentials

1. Copy `lib/services/secrets.examle.dart` to `lib/services/secrets.dart`.
2. Set `spreadsheetId` to your spreadsheet ID.
3. Replace the `serviceAccountJson` value with the **entire contents** of the downloaded JSON file, pasted between the `r'''` and `'''`.

> Paste the file as-is. The `private_key` must keep its `-----BEGIN PRIVATE KEY-----\n` and `\n-----END PRIVATE KEY-----\n` lines, with `\n` as the two characters `\` and `n`. If either marker is missing or damaged, authentication fails and the app shows no data.

`secrets.dart` is listed in `.gitignore`. Never commit it or the downloaded JSON key.

## Running the app

From this directory:

```bash
flutter pub get
flutter run              # choose a device when prompted
```

Or target a platform directly:

```bash
flutter run -d chrome    # web (primary development target)
flutter run -d android   # Android emulator or connected device
flutter run -d windows   # Windows desktop
```

To build a release:

```bash
flutter build web
flutter build apk
```

## Troubleshooting

| Symptom | Likely cause |
|---|---|
| App loads but shows no expenses or goals, and adding items doesn't reach the sheet | The connection failed during startup. Check `secrets.dart` (especially the `private_key` markers), that the sheet is shared with the service account, and that the tab names are exactly `expenses` and `goals`. Errors are written with `dart:developer`'s `log()`, so they appear in the VS Code **Debug Console** or DevTools, not the `flutter run` terminal. |
| Rows are added to the sheet in the wrong columns, or not at all | The header row doesn't match the table above. |
| `The supplied phased action failed with an exception. 26.0.1` in VS Code | VS Code's Gradle import is using a JDK that's too new for Gradle 8.14. Point `java.import.gradle.java.home` at a JDK 17 or 21, such as `C:\Program Files\Android\Android Studio\jbr`. |

## Roadmap

- Data visualization charts for spending by category and over time
