# SwiftBuildProfiler

**SwiftBuildProfiler** is a powerful iOS application designed to analyze, visualize, and optimize out-of-control Xcode build times. Built entirely with native Apple frameworks (SwiftUI, SwiftData, and Charts), it allows developers to directly import and inspect Xcode's raw `.xcactivitylog` files right on their iPhone or iPad.

![SwiftBuildProfiler Banner](https://img.shields.io/badge/Platform-iOS%2017+-blue)
![Tech Stack](https://img.shields.io/badge/Tech-SwiftUI%20%7C%20SwiftData%20%7C%20Charts-cyan)
![Design](https://img.shields.io/badge/Design-Glassmorphism%20%26%20Dark%20Mode-black)

## Key Features

*   **Comprehensive Dashboard:** Get an immediate overview of your build health, including total compile time, module performance summaries, and historical build duration trends via sparkline charts.
*   **Bottleneck Detection:** Instantly identify the exact files and functions dragging down your compilation speed.
    *   **Files:** Sort by duration, line count, or compile-time delta. Filter by module or search by name.
    *   **Functions:** Pinpoint type-checking nightmares and overly complex expressions with severity badges (Critical, Warning, Info).
*   **Build Comparison (Diff):** Compare two different builds side-by-side. See exactly which files got faster and which ones slowed down, down to the millisecond.
*   **Watchlist:** Pin critical files (like deep architectural core files) to your watchlist to monitor their compile times closely across multiple builds.
*   **Direct Log Import:** No intermediate scripts required. AirDrop your `.xcactivitylog` from your Mac to your iPhone, and SwiftBuildProfiler will parse, decompress, and analyze it locally on-device.
*   **Customizable Thresholds:** Tailor the analytics to your project's standards. Adjust what constitutes a "Critical" function or a "Slow" module directly from the Settings tab.

## Tech Stack

*   **UI Framework:** SwiftUI 
*   **Architecture:** MVVM-inspired, utilizing `@EnvironmentObject` for global analysis state.
*   **Persistence:** `SwiftData` for robust, high-performance, on-device storage of historical build records, file profiles, and function profiles.
*   **Data Visualization:** `Swift Charts` for rendering beautiful, interactive trend lines and sparklines.
*   **File Handling:** GZIP decompression and custom regex-based log parsing.

## Screenshots (Features)

1.  **Dashboard:** High-level metrics, module health grids, and sparklines.
2.  **Dosyalar (Files):** Searchable list of the slowest files with animated progress bars.
3.  **Fonksiyonlar (Functions):** Detailed logs of what function took exactly how many ms to type-check.
4.  **Diff (Comparison):** Side-by-side delta visualization of build improvements or regressions.

##  How to Use (Importing Real Data)

Want to see your own project's stats instead of the demo data?

1.  Open your project in Xcode on your Mac.
2.  Build the project (`Cmd + B`).
3.  Open the **Report Navigator** (`Cmd + 9`).
4.  Right-click the latest build log and select **"Show in Finder"**.
5.  AirDrop the `.xcactivitylog` file to your iOS device.
6.  Open **SwiftBuildProfiler**, go to the **Daha Fazla (More)** tab, tap **Log İçe Aktar**, and select the file.

## Requirements

*   iOS 17.0 or newer
*   Xcode 15.0 or newer (for building the app itself)

##  Future Roadmap (Phase 3 Ideas)

*   **GitHub Actions / Xcode Cloud Integration:** Automatically fetch the latest build logs via CI/CD APIs.
*   **Home Screen Widgets:** Monitor your latest build time directly from your iPhone home screen.
*   **Push Notifications:** Get alerted if a developer merges code that increases the build time beyond a set threshold.

---
## 👨‍💻 Author

**Batuhan Küçükaydın**  
Software Engineer | Computer Engineer | iOS Developer  
📫 [LinkedIn](https://linkedin.com/in/batuhankucukaydin) • [GitHub](https://github.com/batukucukaydin) • [Medium](https://medium.com/@batukucukaydin)

