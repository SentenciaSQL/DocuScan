# DocuScan architecture (Phase 1)

## Product

DocuScan is an offline-first Flutter app for Android and iOS. Documents, OCR text, and PDFs stay in application storage. There is no custom backend in this version.

## Layering

```
lib/
  app/          Material 3 theme, GoRouter, bottom shell
  core/         tokens, widgets, path/preferences services
  features/
    home/       dashboard
    scanner/    scan hub (camera arrives in Phase 2)
    documents/  library, search, details
    folders/    default and custom folders
    settings/   persisted preferences
    subscription/ RevenueCat-ready free snapshot
```

UI widgets do not own business rules. Screens read Riverpod notifiers. Settings persist through `PreferencesService` (SharedPreferences). The document library is an in-memory notifier with the same API later phases will back with Drift.

## State

- `flutter_riverpod` 3.x `Notifier` / `Provider` / `FutureProvider`
- `GoRouter` `StatefulShellRoute.indexedStack` keeps Home, Documents, Scan, and Settings alive when switching tabs
- Theme, scanning defaults, OCR language, and library view/sort persist locally

## Subscription abstraction

`SubscriptionService` is the only place a future RevenueCat SDK should plug in. Phase 1 uses `LocalSubscriptionService` and grants every core entitlement. Premium flags exist but do not lock scanning, OCR, PDF, or local organization.

## Scanning strategy (Phase 2+)

| Platform | Capture + edges | OCR |
| --- | --- | --- |
| Android | ML Kit Document Scanner (`google_mlkit_document_scanner` or `cunning_document_scanner`) | `google_mlkit_text_recognition` (Latin) |
| iOS | VisionKit via `cunning_document_scanner`, or camera + crop fallback | `google_mlkit_text_recognition` (Latin only on iOS) |

`google_mlkit_document_scanner` is **Android-only**. iOS must not assume that API exists. English, Spanish, French, and Portuguese all use the Latin recognizer.

Planned follow-up packages (not in Phase 1): `camera`, `cunning_document_scanner`, `google_mlkit_text_recognition`, `image`, `image_cropper`, `pdf`, `printing`, `file_picker`, `share_plus`, `drift` + `sqlite3_flutter_libs`, `local_auth`, `flutter_local_notifications`.
