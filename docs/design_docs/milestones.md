# EchoBoard Project Milestones & Roadmap

This document outlines the detailed development phases, milestones, and status of deliverables for the **EchoBoard** soundboard application.

---

## Milestone 1: Clean Architecture Restructuring & Riverpod Generator Integration
**Status**: Completed ✅  
**Target Completion**: June 2026

### Objectives
- Restructure legacy codebase into a scalable, feature-first Clean Architecture.
- Introduce `riverpod_annotation` and `riverpod_generator` code-generation to modernise state management.
- Eliminate raw `setState` blocks from complex UI logic.

### Deliverables
- [x] Configure dependencies for Riverpod Generator in `pubspec.yaml`.
- [x] Setup directory layers: `domain/`, `data/`, and `presentation/`.
- [x] Minimize `main.dart` and move configurations to a global [EchoBoardApp](file:///d:/lab/projects/echoboard/lib/app.dart).
- [x] Implement functional providers for [StorageService](file:///d:/lab/projects/echoboard/lib/features/soundboard/data/repositories/storage_service.dart) and [MyInstantsService](file:///d:/lab/projects/echoboard/lib/features/soundboard/data/repositories/myinstants_service.dart).
- [x] Run `build_runner` and resolve Dart analyser errors.

---

## Milestone 2: Audio Player Pooling & Multi-Audio Triggering
**Status**: Completed ✅  
**Target Completion**: June 2026

### Objectives
- Support concurrent sound playback (overlapping sounds).
- Implement "Solo Play" mode to stop other sounds when a new one triggers.
- Support loop toggles and volume control settings per sound item.

### Deliverables
- [x] Integrate `audioplayers` package.
- [x] Implement [AudioPlaybackController](file:///d:/lab/projects/echoboard/lib/features/soundboard/presentation/controllers/audio_playback_controller.dart) to manage active player map.
- [x] Bind looping state and volume levels reactively.
- [x] Implement "Stop All" functionality to halt all active players at once.

---

## Milestone 3: On-Device Search & Scraping Engines
**Status**: Completed ✅  
**Target Completion**: June 2026

### Objectives
- Scrape sounds directly on-device from MyInstants.com.
- Download matching MP3 files and cache them locally in the application's document folder.
- Allow users to import local files from their device storage.

### Deliverables
- [x] Implement custom User-Agent headers to fetch HTML data safely.
- [x] Add HTML parser routines for parsing both lists and individual sound detail pages.
- [x] Set up [MyInstantsSearchController](file:///d:/lab/projects/echoboard/lib/features/soundboard/presentation/controllers/myinstants_search_controller.dart) to manage search results, previewing, and downloads.
- [x] Integrate `file_picker` to pick and rename local files.

---

## Milestone 4: Desktop & Mobile Adaptation
**Status**: Completed ✅  
**Target Completion**: June 2026

### Objectives
- Ensure compiling and rendering compatibility on Android, iOS, and Windows.
- Clean up platform specific APIs (e.g. deprecated `FilePicker` getters).
- Implement responsive grids that look beautiful on both wide desktop screens and narrow phones.

### Deliverables
- [x] Verify FilePicker functionality across Windows, iOS, and Android.
- [x] Handle filesystem platform path separators dynamically.
- [x] Implement a multi-column wrap grid in [HomePage](file:///d:/lab/projects/echoboard/lib/features/soundboard/presentation/views/home_page.dart).

---

## Milestone 5: UI/UX Polishing, Animations & Glassmorphism
**Status**: Completed ✅  
**Target Completion**: June 2026

### Objectives
- Apply a premium modern dark theme with glowing ambient blobs.
- Implement glassmorphic card widgets (`GlassCard`).
- Add active pulsing indicators for buttons to show playback progress.

### Deliverables
- [x] Migrate `GlassCard` layout to `core/widgets/`.
- [x] Set up custom [AppTheme](file:///d:/lab/projects/echoboard/lib/core/theme/app_theme.dart) colors (vibrant purple/pink gradients).
- [x] Integrate mouse hover actions and tap scales to give cards tactile feedback.

---

## Milestone 6: Directory Scanning & Auto-Synchronization
**Status**: Completed ✅  
**Target Completion**: June 2026

### Objectives
- Automatically register new files copied or pasted by the user directly into the `EchoBoard` application directory on Windows/Android/iOS.
- Detect deleted files on disk and automatically clean up corresponding metadata.

### Deliverables
- [x] Implement folder-scanning logic in `StorageService`.
- [x] Automatically synchronize the database at app startup.
- [x] Write unit tests and verify path resolutions.

---

## Milestone 7: DJ Mixer Console & Real-time Loop Overlaying
**Status**: Completed ✅  
**Target Completion**: June 2026

### Objectives
- Dedicated DJ dashboard view.
- Overlapping playback, real-time volume mixing, speed (pitch) control, BPM metronome, and quick-cue lists.

### Deliverables
- [x] Design glassmorphic DJ deck interface.
- [x] Implement Tap Tempo averages and visual metronome pulse.
- [x] Enable real-time volume and speed adjustments (from 0.5x to 2.0x) on active channels.
- [x] Implement quick-cue searchable sound picker bottom sheet.

---

## Milestone 8: Windows Accessibility AXTree Bridge Fix
**Status**: Completed ✅  
**Target Completion**: June 2026

### Objectives
- Resolve accessibility bridge errors on Windows desktop caused by high-frequency UI updates.

### Deliverables
- [x] Wrap dynamic DJ Mixer console page in `ExcludeSemantics`.
- [x] Wrap Solo/Overlap choice chip `Tooltip` widgets in `ExcludeSemantics`.
- [x] Verify visual tooltips, sliders, and controls are fully functional.

---

## Milestone 9: Code Hardening, Testing, and Release Preparation
**Status**: In Progress 🟡  
**Target Completion**: July 2026

### Objectives
- Hardening of I/O, security, and state management.
- Splitting large widgets into modular components.
- Setting up unit test suites to assert search scraper reliability.
- Resolving critical runtime animation ticker and layout bottom overflow exceptions.
- Configuring packaging tools for release artifacts.

### Deliverables
- [ ] Create automation script for bundle production.
- [x] Create unit tests asserting `MyInstantsService` parser methods against mock HTML.
- [x] Refactor controllers and state classes to use Freezed for immutability.
- [x] Implement streamed remote downloads with size and SSRF safety validations.
- [x] Refactor large widgets into separate, focused UI components.
- [x] Fix metronome `SingleTickerProviderStateMixin` multiple tickers issue.
- [x] Fix bottom layout overflows in modal bottom sheets when keyboard is displayed.
- [ ] Design custom icons and splash screen animations.

