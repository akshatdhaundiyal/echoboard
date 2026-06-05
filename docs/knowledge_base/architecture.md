# Feature-First Clean Architecture

EchoBoard uses a **Feature-First Clean Architecture** directory layout. By combining feature-first structure (grouping code by feature) with layered clean architecture (separating domain, data, and presentation inside that feature), the app remains scalable, maintainable, and modular.

---

## Folder Hierarchy Breakdown

All soundboard functionality is self-contained within the `lib/features/soundboard` directory:

```
lib/features/soundboard/
├── data/                        # Caches, network clients, repository files
│   └── repositories/            # Exposes methods to presentation (Storage/Scraper)
├── domain/                      # pure entities and interfaces
│   └── models/                  # Pure Dart definitions (SoundItem)
└── presentation/                # UI rendering and state controllers
    ├── controllers/             # Riverpod Notifier & functional providers
    ├── views/                   # Screens (HomePage)
    └── widgets/                 # Reusable layout blocks (SoundTile)
```

---

## Architectural Layers

### 1. Domain Layer
- **Role**: Contains pure entities, models, and domain business rules. It has absolutely zero dependencies on Flutter, databases, network libraries, or state-management frameworks.
- **Key File**: [SoundItem](file:///d:/lab/projects/echoboard/lib/features/soundboard/domain/models/sound_item.dart) defines the metadata properties of a sound (ID, volume, category, emoji, local path, looping status).

### 2. Data Layer
- **Role**: Coordinates read/write actions, caches, downloads, and web scraping operations. It transforms raw data into domain entities.
- **Key Files**:
  - [StorageService](file:///d:/lab/projects/echoboard/lib/features/soundboard/data/repositories/storage_service.dart) - Interacts with `SharedPreferences` to persist JSON metadata list and copies files into the application directory.
  - [MyInstantsService](file:///d:/lab/projects/echoboard/lib/features/soundboard/data/repositories/myinstants_service.dart) - Direct HTTP interface using `http` client to scrape `myinstants.com`.

### 3. Presentation Layer
- **Role**: Handles widgets, UI builders, screen routing, theme settings, and State Management.
- **Key Controllers**:
  - [SoundboardController](file:///d:/lab/projects/echoboard/lib/features/soundboard/presentation/controllers/soundboard_controller.dart) - Manages the loaded list of sounds, filter criteria, and title search queries.
  - [AudioPlaybackController](file:///d:/lab/projects/echoboard/lib/features/soundboard/presentation/controllers/audio_playback_controller.dart) - Pool manager for multi-audio playing, volume parameters, and loop properties.
  - [MyInstantsSearchController](file:///d:/lab/projects/echoboard/lib/features/soundboard/presentation/controllers/myinstants_search_controller.dart) - Coordinates search text query and downloads sounds.

---

## Data Flow Diagram

```mermaid
sequenceDiagram
    participant UI as HomePage / SoundTile
    participant C as SoundboardController
    participant R as StorageService
    participant Disk as Local Disk (App Docs)

    UI->>C: addLocalSound(path, title, emoji...)
    activate C
    C->>R: addLocalSound(path, title, emoji...)
    activate R
    R->>Disk: Copy MP3 to persistent app dir
    R->>R: Save updated list in SharedPreferences
    R-->>C: Return new SoundItem
    deactivate R
    C->>C: Reload local list & categories
    C-->>UI: Update sound list UI state
    deactivate C
```
