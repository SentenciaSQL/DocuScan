# DocuScan

**Your documents, beautifully organized.**

DocuScan is a Flutter mobile app for scanning paper, enhancing pages, extracting text on-device, and saving PDFs in a private local library.

This repository currently ships **Phase 1**: foundation, design system, navigation, Home, Documents, Scan hub, and Settings. Camera capture, OCR, and PDF generation are intentionally not implemented yet.

## Phase 1

### What works

- Material 3 light and dark themes with a teal / navy palette
- Bottom navigation: Home, Documents, prominent Scan, Settings
- Tab state is preserved when switching sections
- Home dashboard: greeting, scan card, stats, quick actions, recent empty state
- Documents library: search, sort, grid/list, default folders, custom folders, empty states
- Settings that persist on device: name, theme, PDF quality, page size, default filter, auto-naming, OCR language, auto-OCR
- Storage screen with real local directory sizes and temp cleanup
- In-app privacy policy, terms, and open-source licenses
- Subscription service abstraction (free tier, no paywall on core features)

### What is not in this build

- Live camera, edge detection, crop editor
- ML Kit OCR
- PDF generation, preview, and sharing
- File import of PDF/JPG/PNG
- Drift/SQLite persistence of documents (library API is ready; storage is in-memory until Phase 6)

The Scan tab is a real entry screen for the capture workflow. Opening the camera explains that capture is the next phase instead of faking a scanner.

## Requirements

- Flutter 3.50 stable (Dart 3.14)
- Android 7.0+ (API 24) — required later by ML Kit / VisionKit scanner plugins
- iOS 15.0+ — required later by Google ML Kit Text Recognition

## Run

```bash
flutter pub get
flutter run
```

Use a physical Android or iOS device, or an emulator / simulator:

```bash
flutter devices
flutter run -d <deviceId>
```

This project does not include a web or desktop target.

## Verify Phase 1 manually

1. Launch the app and confirm the Home greeting, teal scan card, zeroed stats, and empty recent list.
2. Switch to Documents, Settings, and Scan. Return to Home — scroll position and folder chips should still be there.
3. Open Settings → Appearance and switch Light / Dark / System. The change should apply immediately and survive an app restart.
4. Set a display name in Profile. Home should greet you with that name after restart.
5. Change scanning and OCR defaults. Restart and confirm they remain.
6. Create a custom folder from Documents (chip row → New folder). Long-press a custom folder to rename or delete. Default folders cannot be deleted.
7. Open Search. With an empty library you should see the search empty state, not a crash.
8. Open Storage. Document and cache sizes should be real byte counts. Clear temporary files and confirm the toast.
9. Open Privacy policy, Terms, and Open-source licenses.

## Architecture

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

Short version: Clean Architecture without extra layers. Features own domain models and presentation. Riverpod is the composition root. GoRouter owns navigation. SharedPreferences stores settings. Application documents / temp directories are created at startup for later scan and PDF files.

## Packages (Phase 1)

| Package | Role |
| --- | --- |
| `material_ui` | Flutter 3.50 Material 3 widgets |
| `flutter_riverpod` | State and dependencies |
| `go_router` | Navigation + stateful shell |
| `shared_preferences` | Settings |
| `path_provider` | App directories |
| `package_info_plus` | Version in About |
| `intl` | Dates |
| `uuid` | Folder ids |
| `equatable` | Value equality |
| `phosphor_flutter` | Icons |

## Platform notes

- **Android document scanner APIs are not available on iOS.** Phase 2 will use ML Kit Document Scanner on Android (Play services) and VisionKit (or a camera + crop fallback) on iOS.
- OCR via Google ML Kit is on-device. iOS currently supports the Latin script only, which covers English, Spanish, French, and Portuguese.
- No documents leave the device in this version. There is no analytics SDK and no backend.
- Android `minSdk` is 24. iOS deployment target is 15.0.

## Privacy

Scans, PDFs, and OCR text are stored only in the app sandbox. Temporary files can be cleared from Settings. Camera and photo permission strings are already in iOS `Info.plist` for later phases; Android camera permission will be added when capture is implemented so the store listing does not request unused hardware access.

## Next phases (need approval)

2. Camera and document detection  
3. Image editor  
4. OCR  
5. PDF generation  
6. Persistent document management  
7. Polish, permissions, accessibility  
8. Release assets and store metadata
