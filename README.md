# DocuScan

**Your documents, beautifully organized.**

DocuScan is a Flutter mobile app for scanning paper, enhancing pages, extracting text on-device, and saving PDFs in a private local library. Nothing is uploaded.

## What works

- Material 3 light and dark themes with a teal / navy palette
- Bottom navigation: Home, Documents, prominent Scan, Settings
- Native document scanner with automatic edges (ML Kit on Android, VisionKit on iOS)
- Manual camera with flash, lens switch, and gallery import
- Page review, reorder, crop, rotate, filters, brightness, contrast, undo/redo
- On-device OCR (English, Spanish, French, Portuguese — Latin script)
- Searchable PDF generation, preview, print, and share
- Import JPG / JPEG / PNG / PDF into the same library
- Drift persistence: documents, folders, tags, favorites, search including OCR text
- Optional biometric / device-credential app lock
- Storage screen with real local directory sizes and temp cleanup
- In-app privacy policy, terms, and open-source licenses
- Subscription service abstraction (free tier, no paywall on core features)

## Requirements

- Flutter 3.50 stable (Dart 3.14)
- Android 7.0+ (API 24) — ML Kit Document Scanner / VisionKit scanner plugins
- iOS 15.0+ — Google ML Kit Text Recognition

This project does not include a web or desktop target.

## Run

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Use a physical Android or iOS device for the native scanner. The emulator can still import images and PDFs:

```bash
flutter devices
flutter run -d <deviceId>
```

## Manual checks

1. Home → **Start scanning** opens the native document scanner (or a clear permission error). Save a page and confirm it appears in Documents with a thumbnail.
2. Scan hub → gallery / image files / manual camera all reach the review list. Crop, rotate, and a filter persist after Save.
3. After save, Details → Preview PDF opens a real PDF. Share produces a system share sheet. View text shows OCR (or **Recognize text** if auto-OCR was off).
4. Import PDF from Home. Duplicate, rename, move, tag, favorite, and delete (files leave the sandbox).
5. Search matches name, folder, tags, and OCR snippets.
6. Settings → App lock. Enable, background the app, resume, and unlock with biometrics or the device passcode.
7. Theme, display name, scanning, and OCR defaults survive a restart.
8. Create a custom folder; long-press to rename or delete. Default folders cannot be deleted.
9. Storage shows real byte counts. Clear temporary files.

## Architecture

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

Short version: feature-first Clean Architecture without extra layers. Riverpod is the composition root. GoRouter owns navigation. SharedPreferences stores settings. Drift stores the library. Capture, OCR, and PDF run on-device through `DocumentPipeline`.

## Packages

| Package | Role |
| --- | --- |
| `material_ui` | Flutter 3.50 Material 3 widgets |
| `flutter_riverpod` | State and dependencies |
| `go_router` | Navigation + stateful shell |
| `shared_preferences` | Settings |
| `path_provider` / `path` | App directories |
| `drift` + `drift_flutter` + `sqlite3_flutter_libs` | Local library |
| `cunning_document_scanner` | ML Kit / VisionKit capture + edges |
| `camera` | Manual camera fallback |
| `image_picker` / `file_picker` | Gallery and file import |
| `image` / `crop_your_image` | Filters, rotate, crop |
| `google_mlkit_text_recognition` | On-device OCR (Latin) |
| `pdf` / `printing` | Searchable PDF + preview |
| `share_plus` | Share PDF / TXT |
| `permission_handler` | Camera permission |
| `local_auth` | App lock |
| `phosphor_icons` | Icons (Flutter 3.43+ `IconData` is final) |

## Platform notes

- **Android document scanner APIs are not available on iOS.** Android uses ML Kit Document Scanner (Play services) with a crop fallback. iOS uses VisionKit through the same plugin.
- OCR via Google ML Kit is on-device. iOS currently supports the Latin script only, which covers English, Spanish, French, and Portuguese.
- No documents leave the device. There is no analytics SDK and no backend.
- Android `minSdk` is 24. iOS deployment target is 15.0.
- `MainActivity` extends `FlutterFragmentActivity` so `local_auth` can present the biometric prompt.

## Privacy

Scans, PDFs, and OCR text are stored only in the app sandbox. Temporary files can be cleared from Settings. Camera, photos, and Face ID usage strings are in iOS `Info.plist`. Android declares camera, media images, and biometric permissions and requests them at the moment of use.

## Store prep

- Application id: `com.docuscan.docuscan`
- Display name: DocuScan
- Version: `1.0.0+1` in `pubspec.yaml`
- Launcher icons live under `android/app/src/main/res/mipmap-*` and `ios/Runner/Assets.xcassets`
- Signing: debug keys are used for `flutter run --release` until a store keystore / Apple team is attached
- Privacy nutrition: data is not collected; camera and photos are used only for scanning/import; Face ID is optional app lock
