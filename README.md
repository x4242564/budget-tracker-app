# expense_track

My first complete Flutter project.

I often find myself losing track of my expenses and not being consistent enough with filling out my expenses spreadsheet because of the tediousness. So, in response, I made this app to make it easier to add expenses across multiple devices.

This app reads and writes expense data to a live Google Spreadsheet using the Google Sheets API, acting as a real-time cloud database. The data is displayed on an interactive UI with easy list management and date filtering.

Additionally, to keep track of things I want to save for, I also added saving goals.

The 'provider' package is utilized to ensure the UI stays up-to-date across all screens.

While I developed this with a focus on web development, it is fully compatible with iOS and Android emulators.

To run this locally, you will need the Flutter SDK installed on your machine and a Google Cloud Service Account.

I plan on making a goal tracker and data visualization charts.