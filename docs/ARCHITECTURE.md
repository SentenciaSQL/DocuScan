# DocuScan architecture

## Product

DocuScan is an offline-first Flutter app for Android and iOS. Documents, OCR text, and PDFs stay in application storage. There is no custom backend.

## Layering

```
lib/
  app/          Material 3 theme, GoRouter, bottom shell, bootstrap
  core/         tokens, widgets, paths, preferences, biometric lock
  features/
    home/       dashboard
    scanner/    native scanner, camera, capture session, review
    editor/     crop, rotate, filters, undo/redo
    ocr/        on-device Latin text recognition
    pdf/        searchable PDF generation and preview
    documents/  Drift library, folders, search, details
    folders/    default and custom folders
    settings/   persisted preferences and app lock
    subscription/ RevenueCat-ready free snapshot
```

UI widgets do not own business rules. Screens read Riverpod notifiers. Settings persist through `PreferencesService` (SharedPreferences). Documents persist with Drift (`AppDatabase` + `DocumentRepository`). Saving a scan goes through `DocumentPipeline` (enhance → OCR → PDF → thumbnail → upsert).

## State

- `flutter_riverpod` 3.x `Notifier` / `Provider` / `FutureProvider`
- `GoRouter` `StatefulShellRoute.indexedStack` keeps Home, Documents, Scan, and Settings alive when switching tabs
- Capture, crop, and editor routes sit on the root navigator
- Theme, scanning defaults, OCR language, library view/sort, and biometric lock persist locally

## Persistence

| Store | Contents |
| --- | --- |
| SharedPreferences | Settings JSON |
| Drift SQLite (`docuscan`) | Folders, documents, page image paths |
| App documents directory | `scans/`, `pdfs/`, `imports/`, `thumbnails/` |
| Temp directory | Capture and crop scratch files |

Deleting a document removes its row, page files, PDF, and thumbnail.

## Subscription abstraction

`SubscriptionService` is the only place a future RevenueCat SDK should plug in. `LocalSubscriptionService` grants every core entitlement. Premium flags exist but do not lock scanning, OCR, PDF, or local organization.

## Scanning

| Platform | Capture + edges | OCR |
| --- | --- | --- |
| Android | ML Kit Document Scanner via `cunning_document_scanner` (Play services; built-in crop fallback otherwise) | `google_mlkit_text_recognition` (Latin) |
| iOS | VisionKit via `cunning_document_scanner` | `google_mlkit_text_recognition` (Latin only on iOS) |

`google_mlkit_document_scanner` is **Android-only**. iOS must not assume that API exists. English, Spanish, French, and Portuguese all use the Latin recognizer.

A custom `camera` screen is available as a manual fallback. Gallery and file import reuse the same edit → OCR → PDF pipeline.

## PDF

`PdfService` writes one JPEG page per scan page. When OCR ran, nearly-invisible text overlays make the PDF searchable. Quality maps from Settings (low / medium / high). Page size uses A4, Letter, Legal, or the original image size.
