# Daily Expenses Tracker

A small Flutter app for logging daily expenses and seeing, month by month,
where the money went.

## What it does

- Add, edit and delete expenses. Each expense has an amount, a category, a
  date and an optional note.
- Filter by month with the arrows at the top. The next arrow stops at the
  current month, so you can never page into an empty future.
- A running total for the selected month, with the number of entries and the
  average per entry.
- Per-category totals drawn as a horizontal bar chart with a `CustomPainter`.
  No chart package is used.
- Export the selected month as CSV: the rows are copied to the clipboard and
  can be previewed in a dialog before pasting into a spreadsheet.
- Swipe a row left to delete it, tap it to edit.

## Screens

| Home | Expense form |
| --- | --- |
| ![Home](docs/screenshots/expenses-home.png) | ![Expense form](docs/screenshots/expenses-add.png) |

| Screen | Purpose |
| --- | --- |
| Home | Month selector, monthly total, category chart, expense list, CSV export |
| Expense form | Amount, category chips, date picker, note, with validation |

## Getting started

Requires Flutter 3.47 or newer (Dart 3.13+). Built and checked with
Flutter 3.50.4 / Dart 3.14.4.

```bash
flutter pub get
flutter run
```

Run the checks:

```bash
flutter analyze   # no issues
flutter test      # 18 tests, all passing
```

The screenshots above are regenerated with
`flutter test tool/screenshot_test.dart`, which renders the app with sample
data and writes PNGs into `docs/screenshots/`.

## Project structure

```
lib/
  main.dart                       App entry point, wires the store to the UI
  models/expense.dart             Expense model with date normalisation
  models/expense_category.dart    Categories with label, colour and icon
  screens/                        Home overview and add/edit form
  services/                       Persistence, store, statistics, CSV export
  theme/app_theme.dart            Material 3 theme
  utils/formatters.dart           Money, month and date formatting
  widgets/                        Summary card, chart, month selector, tile
test/
  models/                         Model unit tests
  services/                       Statistics, CSV, store and storage tests
  widget_test.dart                Widget tests for the total, chart and list
tool/screenshot_test.dart         Renders docs/screenshots/ from sample data
docs/screenshots/                 Screenshots used in this README
```

## How the chart works

`CategoryChart` measures each category against the largest one and paints a
rounded rect per row inside a `CustomPainter`, with `TextPainter` for the
labels and the amounts. There is no chart dependency and nothing is drawn on
a canvas that is not measured in layout, so it scales with the card width.

## Storage

Expenses are stored on the device as a JSON list in `shared_preferences`
under the key `expenses_v1`. Nothing leaves the device and there is no
backend. `ExpenseRepository` is an interface, so a database or API could be
swapped in without touching the UI.

## CSV format

```
date,category,amount,note
2026-12-23,Food & Groceries,42.50,Lunch
```

Dates are ISO (`yyyy-MM-dd`), amounts use two decimals, and fields containing
a comma, a quote or a line break are quoted with inner quotes doubled.

## Dependencies

`flutter`, `material_ui` and `shared_preferences`. `material_ui` is the
Material 3 widget library that Flutter's own project template uses from 3.47
onward. Statistics are plain Dart functions, the chart is a `CustomPainter`,
formatting is a few lines of Dart, and state is a `ChangeNotifier` read
through `ListenableBuilder`.

## Notes

- The currency label is a single constant (`kCurrencyCode` in
  `lib/utils/formatters.dart`). Change it there to switch currency.
- Clipboard export was chosen over writing a file so the app needs no storage
  permission or extra plugin. Writing a `.csv` file would only need
  `path_provider` plus `File.writeAsString`.
