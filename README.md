# 📍 Favorite Places

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![State Management](https://img.shields.io/badge/Riverpod-State%20Management-blueviolet?style=for-the-badge)](https://riverpod.dev)
[![Database](https://img.shields.io/badge/SQLite-sqflite-003B57?style=for-the-badge&logo=sqlite&logoColor=white)](https://pub.dev/packages/sqflite)
[![Map Provider](https://img.shields.io/badge/CartoDB-Raster%20Tiles-228B22?style=for-the-badge)](https://carto.com/)
[![License](https://img.shields.io/badge/License-MIT-green.svg?style=for-the-badge)](LICENSE)

An intuitive local-first mobile application built with **Flutter** to capture, manage, and navigate to your favorite location spots. The application features native device hardware integration, offline-first SQLite data persistence, reactive state management using **Riverpod**, custom map tile rendering powered by **CartoDB Basemaps**, and external map scheme dispatching (`LSApplicationQueriesSchemes`) to launch on-device navigation tools.

---

## 🌟 Key Features

- 📸 **Native Camera Integration:** High-resolution image capture stored natively in local application directories using `image_picker` and `path_provider`.
- 🗺️ **CartoDB Tile Snapshot Generator:** Mathematical tile conversion (`getTileWithPixelOffset`) fetching dynamic CartoDB raster tiles over HTTP with automatic offline fallback rendering.
- 📍 **GPS Geolocation & Geocoding:** Live coordinate fetching via `location` package with reverse geocoding to human-readable street addresses.
- 🚗 **On-Device Navigation Dispatch:** Deep-links saved coordinates directly into native map applications (Apple Maps, Google Maps, Waze) using configured `LSApplicationQueriesSchemes` URL schemes.
- 💾 **Offline-First Persistence:** Local SQLite database persistence (`sqflite`) storing titles, image file paths, coordinates, and formatted addresses offline.
- ⚡ **Reactive State Management:** Separation of UI and business logic powered by **Flutter Riverpod** (`favorite_place_provider.dart`).

---

## 📂 Project Structure & File Tree

```text
Favorite-Places/
├── android/                                # Android native project configuration
│   └── app/src/main/
│       └── AndroidManifest.xml             # Permissions for camera, location & queries all handled by Flutter packages
├── ios/                                    # iOS native project configuration
│   └── Runner/
│       └── Info.plist                      # Camera/Location permissions & LSApplicationQueriesSchemes had to be added manually
├── lib/
│   ├── main.dart                           # Application entry point & ProviderScope wrapper
│   ├── core/
│   │   ├── constants/
│   │   │   └── location_keys.dart          # (lat, lon) to (tileX, tileY) conversion math & CartoDB tile URL generator
│   │   └── data/
│   │       └── map_snap_image.dart         # HTTP tile loader with fallback byte generator
│   ├── models/
│   │   └── favorite_place_model.dart       # Place & PlaceLocation domain models (Blueprints)
│   ├── providers/
│   │   └── favorite_place_provider.dart    # Riverpod StateNotifier managing SQLite & state
│   ├── screens/
│   │   ├── choose_address.dart             # Full-screen location coordinate picker
│   │   ├── favorite_place.dart             # Main screen displaying list of favorite places
│   │   ├── new_favorite_place.dart         # Creation form screen for adding new places
│   │   └── place_details.dart              # Detailed view with navigation launch actions
│   └── widgets/
│       ├── favorite_place_item.dart        # ListTile widget rendering individual place items
│       ├── favorite_place_list.dart        # ListView rendering all saved favorite places
│       ├── image_input.dart                # Camera picker widget with image preview
│       └── location_input.dart             # GPS fetcher & static CartoDB tile thumbnail display
├── pubspec.yaml                            # Project dependencies and configuration
└── README.md                               # Project documentation
```

---

## 🛠️ Tech Stack & Dependencies

| Category | Package / Tool | Purpose & Usage |
| :--- | :--- | :--- |
| **Framework** | `Flutter` (Dart) | Cross-platform UI compilation for iOS & Android |
| **State Management** | `flutter_riverpod` | Reactive, compile-safe state container |
| **Local Database** | `sqflite` | Local-first relational database storage |
| **File Storage** | `path_provider` & `path` | Local application directory path utility |
| **Hardware** | `image_picker` | Native device camera picker |
| **Location Services** | `location` | Device GPS coordinate acquisition |
| **Map Rendering** | `http` & `CartoDB` | Fetches open-source CartoDB raster tile images via Web Mercator conversion |
| **External Navigation** | `map_launcher` | Dispatches custom map schemes (`applemaps`, `waze`, `googlemaps`) |

---

## 🚀 Module Architecture & Implementation

### 1. Tile Math & CartoDB URL (`lib/core/constants/location_keys.dart`)
* **Tile Calculation:** `LocationKeys.getTileWithPixelOffset(...)` converts raw latitude/longitude coordinates into `tileX`, `tileY`, and pixel offset values at a given zoom level for point icon sticking on map snapshot image.
* **CartoDB URL Formatting:** `LocationKeys.getMapSnapshotURL(...)` formats requests against the open CartoDB Voyager tile endpoint:
  ```dart
  https://cartodb-basemaps-a.global.ssl.fastly.net/rastertiles/voyager/$zoom/$tileX/$tileY.png
  ```

### 2. Map Snapshot Downloader (`lib/core/data/map_snap_image.dart`)
* **HTTP Fetcher:** `MapSnapImage.load()` attempts to download the CartoDB PNG tile with an 8-second timeout.
* **Offline Fallback:** If the network fails or times out, it gracefully fallback-generates a solid 256x256 black PNG image byte array in local temp storage (`_generateBlackPngBytes()`).

### 3. Native Navigation Scheme Dispatching (`lib/screens/place_details.dart`)
* **URL Scheme Queries:** Uses configured `LSApplicationQueriesSchemes` on iOS and `<queries>` on Android to verify external app availability before attempting to open installed navigation platforms.
* **Navigation Endpoints:**
    * **Apple Maps:** `maps://?q=$lat,$lng`
    * **Google Maps:** `googlemaps://?q=$lat,$lng` / `https://www.google.com/maps/search/?api=1&query=$lat,$lng`
    * **Waze:** `waze://?ll=$lat,$lng&navigate=yes`

### 4. **Platform Permissions Configuration & URL Schemes:**

* **IOS (`ios/Runner/Info.plist`):**
    - All required hardware usage descriptions (Camera, GPS) are already inside `info.plist`:
  ```xml
   <key>LSApplicationQueriesSchemes</key>
   <array>
       <string>comgooglemaps</string>  <!-- Google Maps -->
       <string>waze</string>  <!-- Waze -->
   </array>
   <key>NSLocationWhenInUseUsageDescription</key>
   <string>location access for favorite place pin point.</string>
   <key>NSPhotoLibraryUsageDescription</key>
   <string>Pick your favorite place image.</string>
   <key>NSCameraUsageDescription</key>
   <string>Take your favorite place image.</string>
   <key>NSMicrophoneUsageDescription</key>
   <string>Pick your favorite place image.</string>
  ```

* **Android (`android/app/src/main/AndroidManifest.xml`):**
    - All Android permission are handled automatically by Flutter hardware packages.

---

## 💻 Getting Started & Setup

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.x or higher installed)

### Installation Guide

1. **Clone the repository:**
   ```bash
   git clone https://github.com/ChocolateXmas/Favorite-Places.git
   cd Favorite-Places
   ```

2. **Install Flutter packages:**
   ```bash
   flutter pub get
   ```

3. **Run the Application:**
   ```bash
   flutter run
   ```

---

<details>
<summary>📋 Click to view TODO.md roadmap</summary>

### Features & Roadmap
- [ ] **Image Picker:** Allow selecting images from local library.
- [ ] **Location:** Add manual coordinate entry.

*For full details, view [TODO.md](./TODO.md)*

</details>

---

## 📜 Code of Conduct

By participating in this project, you agree to uphold our community guidelines.
Please read our full [Code of Conduct](./CODE_OF_CONDUCT.md) before contributing.

---

## 📬 Contact & Support

* **Bug Reports & Feature Requests:** Please open an issue on the [GitHub Issues](https://github.com/ChocolateXmas/Favorite-Places/issues) page.
* **General Discussions:** Join the conversation on [GitHub Discussions](https://github.com/ChocolateXmas/Favorite-Places/discussions).
* **Security & Private Inquiries:** For security vulnerabilities or private communications, please email **alex.beigel@gmail.com**.
* **GitHub Profile:** [@ChocolateXmas](https://github.com/ChocolateXmas)

---

## 📄 License
Copyright © 2026 [ChocolateXmas](https://github.com/ChocolateXmas). <br />
This project is [MIT](LICENSE) licensed - see the [LICENSE](LICENSE) file for details.
