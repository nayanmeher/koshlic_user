# Koshalic (koshilc_user)

Koshalic is a multi-vendor marketplace Android app for Sambalpuri and Indian ethnic fashion.
Stack: Flutter, Clean Architecture, BLoC/Cubit, GetIt, GoRouter, Dio. Supabase is the planned backend.

Follow the architecture rules in `docs/architecture.md` (layers, folders, naming, repository and use-case conventions). `test/architecture/layer_rules_test.dart` enforces its import rules.

## Development tracker

`Koshalic_Development_Tracker.xlsx` in the project root is the central development tracking document. Keep it current:

- After you finish and verify a piece of work, update the workbook in the same session:
  - **Development Tasks**: set the task's Status and Completed Date, and add evidence in Notes (files, tests run). Add a new task row if the work isn't listed yet.
  - **Change Log**: add one row per change set (date, feature, description, reason, files modified, status).
  - **Bug Tracker**: log any bug you find or fix.
  - When a whole phase is done, check that the **Milestone Tracker** shows it as Completed.
- Mark a task Completed only when the implementation is verified: the code exists, `flutter analyze` is clean, and the relevant tests pass. Otherwise use In Progress, Blocked or On Hold, and say why in Notes.
- Edit the input columns only. Counts, percentages, statuses on Project Overview, Milestone Tracker and Feature Tracker, and the charts, are formulas over Development Tasks and Bug Tracker; don't overwrite them with typed values.
- Use the existing dropdown values for Phase, Feature, Priority and Status so the formulas keep counting correctly.
- Edit with openpyxl (load without `data_only=True` so formulas are kept), and keep the existing formatting.
- There is also a Google Sheets copy, "Koshalic Development Tracker" (https://docs.google.com/spreadsheets/d/1Js84y666R1GpSdGclbTp7qItrUc2OCS8iaFYO4g0bAI/edit). If a Google Drive or Google Sheets connector is available, make the same edits there so both stay in sync. If not, say in your summary that the Google Sheet still needs updating.
