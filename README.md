# EchoBoard

A premium, cross-platform soundboard application built using Flutter. EchoBoard runs completely serverless, utilizing client-side caching and an on-device scraping engine to preview, download, and organize sound effects from MyInstants.com or local device storages.

---

## Key Features

- **Multi-Audio Player Pooling**: Plays overlapping sound effects, loops, and individual volume adjustments per clip. Supports *Solo Play* mode to instantly stop other sounds when a new one triggers.
- **DJ Mixer Console**: Live mixing deck page supporting overlapping loops, real-time volume faders, playback speed adjustments (0.5x to 2.0x), Tap Tempo average calculators, and visual metronome indicators.
- **On-Device Scraper Engine**: Queries and downloads MP3 streams directly from MyInstants.com completely client-side without relying on an external backend.
- **Local File Imports**: Pick and rename any standard audio files (`.mp3`, etc.) from your device's native storage.
- **Directory Auto-Synchronization**: Scans the designated application storage folder for manually copied files, automatically registering them under "Imported" with cleaned-up names.
- **Modern Ambient Dark UI**: Premium glassmorphic cards, hover scaling transitions, and deep purple ambient neon glows.
- **Cross-Platform Compatibility**: Optimized layouts and filesystem adapters for **Windows** (including ExcludeSemantics fixes for Windows Accessibility Tree performance), **Android**, and **iOS**.

---

## Technology Stack

- **Framework**: Flutter (Material 3)
- **State Management**: Riverpod (v3 annotation and code generation model)
- **Audio Playback**: `audioplayers` package with runtime player pools
- **Local Database**: SharedPreferences JSON serialization
- **HTML Parser**: `html` package for DOM queries

---

## Project Structure

```
echoboard/
├── android/                   # Android build configuration
├── ios/                       # iOS build configuration
├── windows/                   # Windows build configuration
├── docs/                      # Comprehensive design and knowledge base docs
│   ├── design_docs/           # Project roadmap and milestones
│   └── knowledge_base/        # Technical explanations (Scraper, Riverpod, Cache)
├── lib/
│   ├── core/                  # Global themes and shared widgets
│   ├── features/
│   │   └── soundboard/        # Self-contained Soundboard feature
│   │       ├── data/          # Local caching and network scrapers
│   │       ├── domain/        # SoundItem entity models
│   │       └── presentation/  # UI Views, custom tiles, and Riverpod controllers
│   └── app.dart               # Root MaterialApp setup
└── test/                      # Unit and widget test suite
```

---

## Getting Started

### Prerequisites

Ensure you have the Flutter SDK installed and configured.
- Flutter version `^3.11.0` or higher.

### Installation

1. Clone the repository and navigate to the project directory:
   ```bash
   git clone <repo-url>
   cd echoboard
   ```

2. Download package dependencies:
   ```bash
   flutter pub get
   ```

3. Run the code generation build:
   ```bash
   flutter pub run build_runner build
   ```

4. Run the application:
   ```bash
   flutter run
   ```

---

## Documentation Index

For deep-dives into the codebase architecture and engineering decisions, refer to:
- **[Roadmap & Milestones](file:///d:/lab/projects/echoboard/docs/design_docs/milestones.md)**
- **[Clean Architecture Layering](file:///d:/lab/projects/echoboard/docs/knowledge_base/architecture.md)**
- **[State Management with Riverpod](file:///d:/lab/projects/echoboard/docs/knowledge_base/state_management.md)**
- **[Device Disk Cache & Media Caching](file:///d:/lab/projects/echoboard/docs/knowledge_base/local_storage.md)**
- **[HTML Scraping Mechanism](file:///d:/lab/projects/echoboard/docs/knowledge_base/scraping_mechanism.md)**
