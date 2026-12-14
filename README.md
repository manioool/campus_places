# Campus Places

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)
![Course](https://img.shields.io/badge/CSCI_4311-Mobile_App_Dev-teal)
![Build Status](https://img.shields.io/badge/Stage-Feature_1_Storage-success)

**Campus Places** is a Flutter mobile application built for International Islamic University Malaysia (IIUM) students to discover, rate, and organize essential campus spots—from cafes and study lounges to recreation halls—with offline local persistence. No more forgetting which building has power sockets or late-night food; everything stays saved right on your phone.

> **Feature 1 Preview (Storage Persistence Check):**
>
> | Initial Seeded List | After Tapping "Test Save" & Restart |
> | :---: | :---: |
> | <img src="screenshots/feature1/storage_check_initial.jpg" width="220" alt="Initial seeded campus places list" /> | <img src="screenshots/feature1/storage_check_after_save.jpg" width="220" alt="Persisted test spots after saving and restarting" /> |

---

## Table of Contents

- [Architecture & Data Flow](#architecture--data-flow)
- [Prerequisites](#prerequisites)
- [Installation & Running](#installation--running)
- [Core Model & Storage Usage](#core-model--storage-usage)
- [Project Structure](#project-structure)
- [Features & Rubric Checklist](#features--rubric-checklist)
- [Team Contributions](#team-contributions)
- [Course & Academic Info](#course--academic-info)

---

## Architecture & Data Flow

The app separates data models, local storage persistence, reusable widgets, and UI screens:

```mermaid
flowchart LR
    UI[Flutter UI Screens] -->|Load / Save List<Place>| SVC[PlaceStorageService]
    SVC -->|encodeList / decodeList| MDL[Place Model JSON]
    MDL <-->|JSON String| PREFS[(SharedPreferencesAsync)]
```

---

## Prerequisites

Before running this project locally, ensure you have:

* **Flutter SDK:** `3.24.0` or higher (`flutter --version`)
* **Dart SDK:** `3.5.0` or higher
* **IDE:** VS Code (with Flutter & Dart extensions) or Android Studio
* **Target Device:** Android Emulator or a physical Android phone (tested via Wireless Debugging on Poco)

---

## Installation & Running

1. **Clone the repository:**
   ```bash
   git clone https://github.com/manioool/campus_places.git
   cd campus_places
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Verify connected devices (Emulator or Wireless ADB):**
   ```bash
   flutter devices
   ```

4. **Run the application:**
   ```bash
   flutter run
   ```

---

## Core Model & Storage Usage

All campus locations are represented by the immutable `Place` model (`lib/models/place.dart`) and persisted locally via `PlaceStorageService` (`lib/services/place_storage_service.dart`):

```dart
// Creating a campus spot and persisting it across app restarts
final storage = PlaceStorageService();
final places = await storage.loadPlaces();

const spot = Place(
  id: 1,
  name: 'Kulliyyah Cafe',
  category: 'Cafes',
  building: 'Block A',
  location: 'KICT Ground Floor',
  rating: 4.5,
  notes: 'Quick lunch between lectures and iced coffee.',
  isFavourite: true,
);

await storage.savePlaces([...places, spot]);
```

---

## Project Structure

```text
campus_places/
├── lib/
│   ├── main.dart                         # App entry point & current Feature 1 storage check
│   ├── models/
│   │   └── place.dart                    # Place data model + JSON encode/decode helpers
│   ├── services/
│   │   └── place_storage_service.dart    # SharedPreferencesAsync persistence & initial seeding
│   ├── widgets/                          # [Upcoming] Reusable UI components (RatingPill)
│   └── screens/                          # [Upcoming] Home, PlaceList, PlaceDetail, AddEdit screens
├── pubspec.yaml                          # Project metadata & shared_preferences dependency
└── README.md                             # Project documentation & progress tracker
```

---

## Features & Rubric Checklist

Progress tracked feature-by-feature across commits:

### Core Specification
- [ ] **Four-Screen Navigation:** Home, Place List, Place Detail, Add/Edit Form, and About connected via `NavigationBar` and `Navigator`
- [x] **Data Model & State:** `Place` model with 8 fields (`id`, `name`, `category`, `building`, `location`, `rating`, `notes`, `isFavourite`)
- [ ] **Full CRUD:** Create, Read (grouped list & detail view), Update, and Delete with confirmation dialog
- [x] **Persistent Storage:** Data survives full app stop and restart using `shared_preferences`
- [ ] **Real-Time Search & Category Filter:** Instant filtering by place name, building, notes, and category
- [ ] **Form Validation:** Multi-rule input validation on Add/Edit Place form
- [ ] **Reusable Custom Widget:** `RatingPill` widget shared across list and detail views

### Chosen Extensions (Group of 4 — 3 Extensions)
- [ ] **E1 — Favourites + Filter:** Toggle favourites on places and filter saved spots
- [ ] **E2 — Sort Menu:** Sort campus places by highest rating or alphabetically (A–Z)
- [ ] **E3 — Stats Card:** Live summary counter of total saved places and favourites on Home screen

---

## Team Contributions

**Group Name:** Emulator | **Topic:** 12 – Campus Places

| Member Name | Matric No. | Assigned Module / Responsibility |
| :--- | :--- | :--- |
| **Muhammad Umair Asyraaf Bin Samsuri** | 2317901 | Home screen, stats dashboard & navigation flow |
| **Muhammad Aqil Hakimi Bin Nazari** | 2312477 | Add/Edit Place screen, form fields & validation rules |
| **Aiman Danial Bin Zainudin** | 2310765 | Place List screen, category grouping, tap-to-edit & delete |
| **Zaid Bin Shamsuddin** | 2318825 | Place Detail screen, favourites toggle & search/filter logic |

---

## Course & Academic Info

* **Course:** CSCI 4311 – Mobile Application Development (Section 1, Semester 1, 2026/2027)
* **Institution:** Kulliyyah of Information and Communication Technology (KICT), IIUM
* **Lecturer:** Mr. Poliyikandiyil Ahammad Ali
* **License:** Developed for academic coursework at IIUM.