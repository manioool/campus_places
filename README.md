<div align="center">
  <img src="assets/icon/app_icon.png" width="88" height="88" alt="Campus Places App Icon" />
  <h1>Campus Places</h1>
</div>

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)
![Course](https://img.shields.io/badge/CSCI_4311-Mobile_App_Dev-teal)
![Build Status](https://img.shields.io/badge/Stage-Feature_7_PlacePhotos-success)

**Campus Places** is a Flutter mobile application built for International Islamic University Malaysia (IIUM) students to discover, rate, and organize essential campus spots—from cafes and study lounges to recreation halls—with offline local persistence. No more forgetting which building has power sockets or late-night food; everything stays saved right on your phone.

> **Feature 1 Preview (Storage Persistence Check):**
>
> | Initial Seeded List | After Tapping "Test Save" & Restart |
> | :---: | :---: |
> | <img src="screenshots/feature1/storage_check_initial.jpg" width="210" alt="Initial seeded campus places list" /> | <img src="screenshots/feature1/storage_check_after_save.jpg" width="210" alt="Persisted test spots after saving and restarting" /> |
>
> **Feature 2 Preview (Reusable `RatingPill` Widget):**
>
> | Standard & Compact `RatingPill` Sizes |
> | :---: |
> | <img src="screenshots/feature2/rating_pill_preview.jpg" width="220" alt="RatingPill widget in standard and compact sizes on Poco device" /> |
>
> **Feature 3 Preview (Add / Edit Place Form & Validation):**
>
> | Add Place Form | Edit Place Form |
> | :---: | :---: |
> | <img src="screenshots/feature3/add_place_form.jpg" width="210" alt="Empty Add Place form on Poco device" /> | <img src="screenshots/feature3/edit_place_form.jpg" width="210" alt="Edit Place form pre-filled with Kulliyyah Cafe" /> |
>
> | Validation Errors & Snackbar | Feature 3 Preview List |
> | :---: | :---: |
> | <img src="screenshots/feature3/form_validation_error.jpg" width="210" alt="Form validation errors shown on required fields when saving empty" /> | <img src="screenshots/feature3/add_edit_preview_list.jpg" width="210" alt="Feature 3 preview screen with Add Place button" /> |
>
> **Feature 4 Preview (Place Detail & Delete Confirmation):**
>
> | Feature 4 Preview List | Place Detail View | Delete Confirmation Dialog |
> | :---: | :---: | :---: |
> | <img src="screenshots/feature4/place_detail_preview_list.jpg" width="195" alt="Feature 4 preview list of IIUM Gombak campus spots" /> | <img src="screenshots/feature4/place_detail_view.jpg" width="195" alt="Place Detail screen showing building, location, notes, RatingPill, and Favourite toggle" /> | <img src="screenshots/feature4/delete_confirm_dialog.jpg" width="195" alt="AlertDialog confirming place deletion" /> |
>
> **Feature 5 Preview (Grouped Place List, Search, Filter & Sort):**
>
> | Grouped by Category | Real-Time Search (`KICT`) |
> | :---: | :---: |
> | <img src="screenshots/feature5/place_list_grouped.jpg" width="210" alt="All Places grouped by category with compact RatingPill badges" /> | <img src="screenshots/feature5/place_list_search.jpg" width="210" alt="Real-time search filtering results for KICT" /> |
>
> | Favourites Filter Active | Sort Menu (Rating / A–Z) |
> | :---: | :---: |
> | <img src="screenshots/feature5/place_list_favourites.jpg" width="210" alt="Favourite Places filtered using the Favourites chip" /> | <img src="screenshots/feature5/place_list_sort_menu.jpg" width="210" alt="Sort popup menu showing Highest Rating and Alphabetical options" /> |
>
> **Feature 6 Preview (Home Dashboard, Stats Card & About Screen):**
>
> | Home Screen & Stats Card | About Screen & Team Info |
> | :---: | :---: |
> | <img src="screenshots/feature6/home_screen_stats.jpg" width="210" alt="Home screen with quick search, Browse All Places, Favourites, and live Campus Places Summary stats card" /> | <img src="screenshots/feature6/about_screen.jpg" width="210" alt="About Campus Places screen displaying course info and Group Emulator members" /> |
>
> **Feature 7 Preview (Place Photos, Gallery & Full-Screen Viewer):**
>
> | Place Detail Photos Strip | Gallery / Camera Source Sheet | Full-Screen Photo Viewer |
> | :---: | :---: | :---: |
> | <img src="screenshots/feature7/place_detail_photos.jpg" width="195" alt="Place Detail screen showing attached place photos and Add Photo button" /> | <img src="screenshots/feature7/photo_source_picker.jpg" width="195" alt="Bottom sheet offering Choose from Gallery and Take a Photo" /> | <img src="screenshots/feature7/photo_viewer.jpg" width="195" alt="Full-screen swipeable and zoomable photo viewer" /> |
>
> **Updated UI Preview (Custom App Icon, Team Avatars & Member Profile Screen):**
>
> | Home Screen with App Icon | About Screen with Team Avatars | Member Profile Detail Screen |
> | :---: | :---: | :---: |
> | <img src="screenshots/updated/home_screen_stats.jpg" width="210" alt="Updated Home screen displaying custom app icon in AppBar and stats card" /> | <img src="screenshots/updated/about_team_avatars.jpg" width="210" alt="Updated About screen displaying custom app icon and tappable Group Emulator member cards with photos" /> | <img src="screenshots/updated/member_profile_screen.jpg" width="210" alt="MemberProfileScreen showing member portrait, matric number, role badge, and key modules built" /> |

---

## Table of Contents

- [Architecture & Data Flow](#architecture--data-flow)
- [IIUM Gombak Campus Reference](#iium-gombak-campus-reference)
- [Prerequisites](#prerequisites)
- [Installation & Running](#installation--running)
- [Core Model, Storage & Widget Usage](#core-model-storage--widget-usage)
- [Project Structure](#project-structure)
- [Features & Rubric Checklist](#features--rubric-checklist)
- [Demo Videos (Unlisted)](#demo-videos-unlisted)
- [Team Contributions](#team-contributions)
- [Course & Academic Info](#course--academic-info)

---

## Architecture & Data Flow

The app separates data models, local storage persistence, reusable widgets, and UI screens:

```mermaid
flowchart LR
    SHL[MainShellScreen] --> HOM[HomeScreen + Stats Card]
    SHL --> LST[PlaceListScreen]
    SHL --> DTL[PlaceDetailScreen]
    SHL --> FRM[AddEditPlaceScreen]
    SHL --> ABT[AboutScreen]
    ABT -->|Tap Member Card| PRF[MemberProfileScreen]
    LST & DTL -->|Renders Rating| WID[RatingPill Widget]
    DTL -->|Gallery & Viewer| GAL[PlacePhotoGallery]
    DTL -->|Pick / Save / Delete| IMG[PlaceImageService]
    SHL -->|Load / Save List<Place>| SVC[PlaceStorageService]
    SVC -->|encodeList / decodeList| MDL[Place Model JSON]
    MDL <-->|JSON String| PREFS[(SharedPreferencesAsync)]
```

---

## IIUM Gombak Campus Reference

Locations and the searchable building picker align with the **IIUM Gombak** campus layout:

- **Kulliyyahs:** KICT, KOE, KAED, EDU, HS, CELPAD, AIKOL, KENMS, IRK
- **Facilities & Gates:** ICC, Main Audi, Mosque, Library, Admin, OSeM, Clinic, Stadium, Female Sport Complex, Male Sport Complex, Wadi Budi, Workshop, Main Gate, Gate 2, Gate 3
- **Mahallahs:** Ruqayyah, Maryam, Asiah, Halimah, Aminah, Asma, Hafsa, Salahuddin, Sumayyah, Nusaibah, Safiyyah, Ali, Zubair, Bilal, Siddiq, Faruq, Uthman

---

## Prerequisites

Before running this project locally, ensure you have:

- **Flutter SDK:** `3.24.0` or higher (`flutter --version`)
- **Dart SDK:** `3.5.0` or higher
- **IDE:** VS Code (with Flutter & Dart extensions) or Android Studio
- **Target Device:** Android Emulator or a physical Android phone (tested via Wireless Debugging on Poco)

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

## Core Model, Storage & Widget Usage

### 1. Model & Local Persistence
All campus locations are represented by the immutable `Place` model (`lib/models/place.dart`) and persisted locally via `PlaceStorageService` (`lib/services/place_storage_service.dart`):

```dart
final storage = PlaceStorageService();
final places = await storage.loadPlaces();

const spot = Place(
  id: 1,
  name: 'KICT Student Lounge & Cafe Area',
  category: 'Study Areas',
  building: 'KICT',
  location: 'KICT Complex, Near Gate 2',
  rating: 4.8,
  notes: 'Convenient study and discussion spot near KOE and KAED.',
  isFavourite: true,
);

await storage.savePlaces([...places, spot]);
```

### 2. Reusable `RatingPill` Widget
Use `RatingPill` (`lib/widgets/rating_pill.dart`) across screens—compact in list tiles and standard-sized in detail headers:

```dart
// Compact pill for list rows
const RatingPill(rating: 4.5, compact: true);

// Standard pill for detail views
const RatingPill(rating: 4.8);
```

### 3. Add / Edit Form & Validation
`AddEditPlaceScreen` (`lib/screens/add_edit_place_screen.dart`) handles both creating and editing a `Place`, validates required and length rules via `GlobalKey<FormState>`, and returns the saved `Place` on pop:

```dart
final Place? savedPlace = await Navigator.of(context).push<Place>(
  MaterialPageRoute<Place>(
    builder: (_) => AddEditPlaceScreen(existingPlace: existing),
  ),
);
```

### 4. Place Detail, Favourites & Delete Confirmation
`PlaceDetailScreen` (`lib/screens/place_detail_screen.dart`) renders full place details alongside `RatingPill`, toggles `isFavourite`, opens edit mode, and prompts an `AlertDialog` before deleting:

```dart
PlaceDetailScreen(
  place: place,
  onToggleFavourite: () => _toggleFavourite(place.id),
  onEdit: () => _editPlace(place),
  onDeleteConfirmed: () => _deletePlace(place.id),
  onImagesChanged: (paths) => _updateImages(place.id, paths),
);
```

### 5. Grouped Place List, Search, Filter & Sort
`PlaceListScreen` (`lib/screens/place_list_screen.dart`) groups places by category, filters in real time by search query, category chips, or favourites, and sorts by rating or name:

```dart
PlaceListScreen(
  places: places,
  onAddPlace: _addPlace,
  onOpenDetail: _openDetail,
  onEditPlace: _editPlace,
  onDeletePlace: _deletePlace,
);
```

### 6. Home Dashboard & Multi-Screen Navigation Shell
`MainShellScreen` (`lib/screens/main_shell_screen.dart`) coordinates persistent state across `HomeScreen`, `PlaceListScreen`, `PlaceDetailScreen`, `AddEditPlaceScreen`, and `AboutScreen` via `NavigationBar` and `Navigator`:

```dart
HomeScreen(
  places: _places,
  onNavigateToList: _navigateToList,
  onAddPlace: _openAddPlace,
);
```

### 7. Place Photos & Gallery
`PlaceImageService` (`lib/services/place_image_service.dart`) and `PlacePhotoGallery` (`lib/widgets/place_photo_gallery.dart`) let users attach camera or gallery photos to a `Place`, store relative paths under `place_images/` in the app documents directory, and zoom/swipe photos in full screen:

```dart
final String? savedPath = await PlaceImageService().pickAndSave(
  ImageSource.gallery,
);

PlacePhotoGallery(
  imagePaths: place.imagePaths,
  onAddPhoto: _addPhoto,
  onRemovePhoto: _removePhoto,
);
```

---

## Project Structure

```text
campus_places/
├── assets/
│   ├── icon/
│   │   └── app_icon.png                  # Custom adaptive launcher icon (1024x1024)
│   └── team/
│       ├── umair.jpg                     # Team member portrait (Umair)
│       ├── aqil.jpg                      # Team member portrait (Aqil)
│       ├── aiman.jpg                     # Team member portrait (Aiman)
│       └── zaid.jpg                      # Team member portrait (Zaid)
├── lib/
│   ├── main.dart                         # Lightweight app entry point launching MainShellScreen
│   ├── models/
│   │   └── place.dart                    # Place data model + imagePaths & JSON helpers
│   ├── services/
│   │   ├── place_storage_service.dart    # SharedPreferencesAsync persistence & IIUM seed data
│   │   └── place_image_service.dart      # Camera/gallery picker & local photo file manager
│   ├── widgets/
│   │   ├── rating_pill.dart              # Reusable star rating badge widget
│   │   └── place_photo_gallery.dart      # Horizontal photo strip & full-screen zoom viewer
│   └── screens/
│       ├── main_shell_screen.dart        # Root NavigationBar & persistent state coordinator
│       ├── home_screen.dart              # Home search, quick actions & live stats card (E3)
│       ├── about_screen.dart             # App info & tappable Group Emulator team cards
│       ├── member_profile_screen.dart    # Dedicated member portrait, bio & module contribution screen
│       ├── place_list_screen.dart        # Grouped list with search, filter, sort & CRUD
│       ├── place_detail_screen.dart      # Detail view with photos, favourite toggle & delete dialog
│       └── add_edit_place_screen.dart    # Add/Edit form with IIUM map picker & validation
├── screenshots/
│   ├── feature1/                         # Feature 1 storage verification screenshots
│   ├── feature2/                         # Feature 2 RatingPill preview screenshot
│   ├── feature3/                         # Feature 3 Add/Edit form & validation screenshots
│   ├── feature4/                         # Feature 4 Place Detail & delete dialog screenshots
│   ├── feature5/                         # Feature 5 grouped list, search, filter & sort screenshots
│   ├── feature6/                         # Feature 6 Home stats card & About screen screenshots
│   ├── feature7/                         # Feature 7 Place photos strip, picker & full-screen viewer
│   └── updated/                          # Updated UI screenshots (app icon, team avatars & profile screen)
├── test/
│   └── widget_test.dart                  # Unit & widget tests for Place imagePaths and photo UI
├── pubspec.yaml                          # Project metadata, dependencies & asset declarations
└── README.md                             # Project documentation & progress tracker
```

---

## Features & Rubric Checklist

Progress tracked feature-by-feature across commits:

### Core Specification
- [x] **Four-Screen Navigation:** Home, Place List, Place Detail, Add/Edit Form, and About connected via `NavigationBar` and `Navigator`
- [x] **Data Model & State:** `Place` model with 8 core fields + `imagePaths`, full CRUD, and JSON serialization
- [x] **Full CRUD:** Create, Read (grouped list & detail view), Update, and Delete with confirmation dialog
- [x] **Persistent Storage:** Data and attached photo files survive full app stop and restart using `shared_preferences` and app documents storage
- [x] **Real-Time Search & Category Filter:** Instant filtering by place name, building, notes, and category
- [x] **Form Validation:** Multi-rule input validation on Add/Edit Place form
- [x] **Reusable Custom Widget:** `RatingPill` and `PlacePhotoGallery` widgets shared cleanly across views

### Chosen Extensions (Group of 4 — 3 Extensions + Photo Attachments)
- [x] **E1 — Favourites + Filter:** Toggle favourites on places (`PlaceDetailScreen`) and filter saved spots
- [x] **E2 — Sort Menu:** Sort campus places by highest rating or alphabetically (A–Z)
- [x] **E3 — Stats Card:** Live summary counter of total saved places and favourites on Home screen
- [x] **Photo Attachments & Viewer:** Add photos from gallery or camera, view in full-screen zoomable viewer, and remove/clean up files

---

## Demo Videos (Unlisted)

Each member records their own demo segment as an **Unlisted** YouTube video (~3–4 minutes each, ~15 minutes total):

| Member | Demonstrates | Link |
| :--- | :--- | :--- |
| **Muhammad Umair Asyraaf Bin Samsuri** | Place list, detail screen & navigation | `https://youtu.be/3sE7O_K71qI` |
| **Muhammad Aqil Hakimi Bin Nazari** | Add form, validation & IIUM map picker | `https://youtu.be/JLl4PYojA1o` |
| **Aiman Danial Bin Zainudin** | Edit place, delete dialog & saved data | `https://youtu.be/3MypikwG9TY` |
| **Zaid Bin Shamsuddin** | Search/filter/sort, photo viewer, app restart | `https://youtu.be/YI6fB4cyBmY` |


## Team Contributions

**Group Name:** Emulator | **Topic:** 12 – Campus Places

| Member Name | Matric No. | Assigned Module |
| :--- | :--- | :--- |
| **Muhammad Umair Asyraaf Bin Samsuri** | 2317901 | Places list, detail screen & navigation |
| **Muhammad Aqil Hakimi Bin Nazari** | 2312477 | Add place form, validation & IIUM map picker |
| **Aiman Danial Bin Zainudin** | 2310765 | Edit place, delete confirmation dialog & local storage |
| **Zaid Bin Shamsuddin** | 2318825 | Search/filter/sort, photos & viewer, home stats, about/profile & restart check |

---

## Course & Academic Info

- **Course:** CSCI 4311 – Mobile Application Development (Section 1, Semester 1, 2026/2027)
- **Institution:** Kulliyyah of Information and Communication Technology (KICT), IIUM
- **Lecturer:** Mr. Ahammad Ali Poyilikandiyil
- **License:** Developed for academic coursework at IIUM.