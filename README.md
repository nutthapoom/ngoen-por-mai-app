# ngoen_por_mai

A new Flutter project.

## Google Sheets sync

The app syncs through a Google Apps Script Web App endpoint. This keeps Google
credentials out of the Flutter app.

1. Create or open a Google Sheet.
2. Go to Extensions > Apps Script.
3. Paste the contents of `scripts/google_sheets_api.gs`.
4. Deploy > New deployment > Web app.
5. Set "Execute as" to yourself and "Who has access" to your account or anyone
   with the link, depending on your use case.
6. Copy the Web App URL.
7. Open the app Settings page, paste the URL, tap connect, then use upload or
   download.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
