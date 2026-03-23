/// Instructions on how to run this project:
/// 1. Duplicate this file and rename the copy to 'secrets.dart'.
/// 2. Get your own Google Sheets Spreadsheet ID from your browser URL.
/// 3. Create a Google Cloud Service Account and download the JSON credentials.
/// 4. Paste your ID and the raw JSON string into the variables below.
///
/// Note: 'secrets.dart' is added to .gitignore and will not be pushed to your repository.
library;

class Secrets {
  // Replace with your Google Sheets ID
  static const String spreadsheetId = 'YOUR_SPREADSHEET_ID_HERE';

  // Replace with the exact contents of your downloaded Service Account JSON file
  static const String serviceAccountJson = r'''
  {
    "type": "service_account",
    "project_id": "YOUR_PROJECT_ID",
    "private_key_id": "YOUR_PRIVATE_KEY_ID",
    "private_key": "YOUR_PRIVATE_KEY",
    "client_email": "YOUR_SERVICE_ACCOUNT_EMAIL",
    "client_id": "YOUR_CLIENT_ID",
    "auth_uri": "https://accounts.google.com/o/oauth2/auth",
    "token_uri": "https://oauth2.googleapis.com/token",
    "auth_provider_x509_cert_url": "https://www.googleapis.com/oauth2/v1/certs",
    "client_x509_cert_url": "YOUR_CERT_URL"
  }
  ''';
}