# Field Visits App

A Flutter app for rural health workers to record household visits offline.
This is Task 1: data model and local Hive storage.

## Schema

```
+----------------------+        +------------------------+        +----------------------+
|      Household       | 1    * |         Visit          | 1    * |        Photo         |
|     (typeId 0)       |--------|       (typeId 1)       |--------|     (typeId 2)       |
+----------------------+        +------------------------+        +----------------------+
| id: String           |        | id: String             |        | id: String           |
| headName: String     |        | householdId: String    |        | visitId: String      |
| village: String      |        | visitDate: DateTime    |        | filePath: String     |
| memberCount: int     |        | notes: String          |        | takenAt: DateTime    |
| phone: String        |        | synced: bool           |        +----------------------+
| createdAt: DateTime  |        +------------------------+
+----------------------+
```

- One household has many visits (`Visit.householdId` -> `Household.id`).
- One visit has many photos (`Photo.visitId` -> `Visit.id`).
- `Visit.synced` is false by default. It will be used by the sync queue in a later task.
- Photos store only the file path, not the image bytes, to keep the database small.

## Hive boxes

| Box | Type | Key |
|-----|------|-----|
| `households` | `Box<Household>` | household id (e.g. H001) |
| `visits` | `Box<Visit>` | visit id (e.g. V001) |
| `photos` | `Box<Photo>` | photo id |

All three adapters are registered and the boxes are opened in `main()` in `lib/main.dart`, before `runApp`.

## Why Hive

- **Works fully offline.** Data lives on the device, which is what field workers need in villages with no network.
- **Fast and light.** It is a small key-value database written in pure Dart, which suits low-end Android phones.
- **Simple with Dart objects.** `build_runner` generates type adapters, so models are stored directly without writing SQL.
- **Easy to sync later.** Records have string ids and a `synced` flag, so a sync queue can find unsent visits.
- **Trade-off.** Hive has no relational queries or joins, so linking visits to households is done in Dart code with ids. For this app's size that is acceptable.

## Sample data

`lib/sample_data.dart` adds 10 households and 20 visits if the boxes are empty.
The app runs it at start, and you can also run it from the command line:

```
dart run bin/populate.dart
```

The script writes to a local `hive_data/` folder (ignored by git).

## Setup

1. Install the Flutter SDK
2. `git clone https://github.com/arjumand450/field-visits-app`
3. `flutter pub get`
4. `dart run build_runner build --delete-conflicting-outputs`
5. `flutter run -t lib/main.dart`

## Household entry UI (Task 2)
- `HouseholdListPage` shows all households with an add button. Tapping a row opens the form to edit it.
- `HouseholdFormPage` validates required fields (name, village, members, phone) before saving.
- In edit mode, a visit can be added with notes and a "Capture photo" button.
  The camera is mocked: the button stores a dummy path (`/mock/photos/photo_<time>.jpg`)
  in the `Visit.photoPath` field and also saves a `Photo` record.
- `HouseholdRepository` (a `ChangeNotifier` exposed with Provider) writes to Hive and calls
  `notifyListeners()`, so the list updates when a household is added or edited.

  ## Background sync (Task 3)
- `Visit.synced` is the status flag. New visits are `false` and become `true` after a successful POST.
- `SyncService` (`lib/services/sync_service.dart`) watches connectivity with `connectivity_plus`
  and scans Hive for unsynced visits.
- Each unsynced visit is POSTed to a mock REST endpoint (`jsonplaceholder.typicode.com/posts`).
  On failure it retries with exponential backoff (2 s, 4 s, 3 attempts).
- A timer runs the sync every 5 minutes, and it also runs when the network comes back.
- Every attempt, success and failure is printed to the console with the `[Sync]` prefix.
- A status bar shows "Syncing...", "Offline", or "All synced". Households with unsynced visits are highlighted.