# PaperLite — Android PDF reader

PaperLite is a small native Android PDF reader project written in Kotlin and Jetpack Compose.

## What is implemented

- **Local PDF opening:** Android Storage Access Framework (`ACTION_OPEN_DOCUMENT` via `OpenDocument`) with persisted read permission. No broad storage permission is requested.
- **Native page rendering:** Android `PdfRenderer` renders pages on `Dispatchers.IO`. Pages are displayed in a `LazyColumn`; only composed/near-visible pages are rendered. A process-wide LRU bitmap cache is capped at the smaller of 48 MiB or one eighth of the VM heap (with a 12 MiB floor).
- **Reading position and recents:** recent documents and the last visible page are saved locally using `SharedPreferences`.
- **Zoom and navigation:** vertical continuous scrolling, two-finger pinch, double-tap zoom, pan while zoomed, fit-width/fit-page/reset controls, page jump and page counter.
- **Actual PDF text:** PDFBox-Android is created lazily, only after a text-selection or search gesture. It uses temp-file-backed PDF loading and extracts text positions from the PDF rather than attempting to select pixels in the rendered bitmap.
- **Selection and copy:** long-press selects the closest word; dragging extends the selection and the visible selection handles can be dragged. Copy writes the extracted text to Android's clipboard.
- **Highlights:** yellow, green, blue and pink highlights are stored as page-relative rectangles in the app's private preferences. The source PDF is not modified. Existing highlights can be removed from the Highlights list.
- **Search and sharing:** text search returns matching pages; PDF sharing uses the original content URI and read grant.
- **Theme and reading mode:** simple light/dark application themes and immersive full-screen reading mode.

## Known limitations (important)

1. **Scanned/image-only PDFs:** they display normally, but they have no underlying text layer. Copy, search and text highlights therefore cannot work on those pages. OCR is intentionally not bundled, to keep the app smaller and avoid a large on-device OCR dependency.
2. **Selection geometry:** PDFBox text geometry is mapped to the page using normalized page coordinates. It is designed for ordinary text PDFs; some unusual PDFs (rotated text, complex columns, vertical writing, unusual crop boxes or malformed character maps) may need per-document tuning. A real-device validation pass is still required.
3. **Rendering limits:** the bitmap cache and per-page pixel cap protect lower-memory devices. Extremely high zoom on very large pages can become softer after the 3,072 px render-width cap; this version does not implement tiled rendering.
4. **Encrypted/password-protected PDFs:** support depends on the Android PDF renderer and is not implemented as a password-entry flow.
5. **Compatibility:** `PdfRenderer` requires API 21; the project uses `minSdk 23` for a practical modern baseline.

## Project configuration

- Android Gradle Plugin: 8.7.3
- Gradle: 8.9
- Kotlin: 2.0.21
- Compose BOM: 2024.12.01
- `compileSdk`: 35
- `targetSdk`: 35
- `minSdk`: 23
- Java/JVM target: 17

The page renderer is Android's built-in `android.graphics.pdf.PdfRenderer`. PDFBox-Android (`com.tom-roush:pdfbox-android:2.0.27.0`) is used only for text extraction and positioning. Its resources are initialized from the application context before the first text operation.

## Build the APK

### Android Studio

1. Install Android Studio with Android SDK Platform 35 and a JDK 17 runtime.
2. Open the `PaperLite` folder (the folder containing `settings.gradle.kts`).
3. Allow Gradle sync to download the declared dependencies.
4. Select **Build → Build Bundle(s) / APK(s) → Build APK(s)**.
5. The debug APK is normally written to `app/build/outputs/apk/debug/app-debug.apk`.

### Command line

On macOS/Linux:

```bash
./gradlew :app:assembleDebug
```

On Windows:

```bat
gradlew.bat :app:assembleDebug
```

The included small bootstrap scripts download Gradle 8.9 on first use if it is not installed locally. The Android SDK (including Platform 35 and Build Tools) must already be installed and configured through `ANDROID_HOME` or Android Studio.

For a release APK:

```bash
./gradlew :app:assembleRelease
```

A release build is minified but is **not signed for distribution**. Configure your own signing config before publishing.

## Test checklist

The app source has not been run on an Android emulator or physical device in this environment. Before treating it as production-ready, test at least:

| Test document/device case | Expected result |
|---|---|
| Small selectable-text PDF | Opens, scrolls, selects, copies, highlights, searches |
| 300–1,000 page PDF | Opens without eagerly rendering every page; scrolls with bounded bitmap cache |
| Scanned/image-only PDF | Pages display; selection/search report that no selectable text is present |
| Mixed portrait/landscape pages | Each page retains its own aspect ratio |
| Rotated pages / unusual crop boxes | Verify text-selection and saved-highlight alignment carefully |
| Reopen an existing document | Restores page and saved highlights |
| Zoom on a 4 GB RAM device | Verify pinch/pan responsiveness and memory pressure |
| Share to another app | Receiver can open the original PDF URI |
| Denied/expired URI permission | A readable error is shown instead of a crash |

## Notes

- No analytics, ads, background services, or broad storage permissions are included.
- All recent-document metadata, reading progress and highlights remain in the app's private data. Uninstalling the app removes them.
- Original PDF files are never modified by the highlight feature.
