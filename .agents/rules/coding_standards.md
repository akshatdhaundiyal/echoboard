---
title: Coding Standards
description: General engineering, UI/UX, security, and performance standards for code maintainability and robustness.
---

# Coding Standards

These standards ensure maintainability, security, and performance across all projects.

## 🛠 Tech Stack Manifest

*   **Runtime/Package Management**: Flutter/Dart (pubspec.yaml)
*   **Backend Framework**: Serverless client-side scraping & storage services
*   **Frontend Framework**: Flutter Material 3 Dashboard (Cross-platform: Windows, Android, iOS)
*   **Styling Engine**: Custom glassmorphic styling tokens with global [AppTheme](file:///d:/lab/projects/soundboard/lib/core/theme/app_theme.dart)
*   **Database Engine**: SharedPreferences local JSON cache & Local Audio Directory Caching
*   **State Management**: Riverpod v3 with `@riverpod` Generator code generation

---

## 🏗 General Engineering Principles

### 1. Type Integrity
- **Strict Typing**: Use strict type hints and interfaces. Avoid `dynamic` types unless explicitly justified and documented.
- **Validation**: Every external interface (API response, file path metadata, JSON maps) must have a validation/parsing layer (e.g. `fromJson()` factory with bounds and type assertions).

### 2. State Management
- **Modular Design**: Split state by domain or feature (e.g., soundboard state separated from audio playing state and web search state).
- **Controlled Mutations**: All state changes must be performed via dedicated Notifier actions to ensure predictability. Do not mix business logic inside widget `setState` calls.
- **Absolute Imports**: Always use absolute package imports (`package:soundboard/...`) instead of relative imports (`../`).

### 3. Separation of Concerns
- **Logic Location**: Business logic belongs in Riverpod Notifiers/Controllers, database/scraping logic in repositories/services, and rendering inside UI widgets.
- **No Leaky Abstractions**: Views should not know about the HTML structure of scraped pages or internal SQL/file path operations.

---

## 🎨 UI/UX Standards

- **Consistency**: Use a unified design system. Reuse components and styling tokens.
- **Premium Feel**: Use subtle gradients, glassmorphism card layouts (`GlassCard`), and outfit typography.
- **Responsiveness**: All pages must render cleanly on narrow mobile portrait screens (e.g., 360px width) up to wide desktop monitors. Use `GridView` with flexible cross-axis limits.
- **Micro-Animations**: Add hover effects and touch scaling animation (`AnimatedScale`) to make interactions feel premium and tactile.

---

## 🔒 Security Standards

- **Inputs Sanitation**: Sanitize and escape all queries before embedding in network query params.
- **User-Agent Management**: Include realistic browser headers for web scraping requests to avoid getting blocked or flagged by cloud application firewalls.
- **Private Data Storage**: Keep cached MP3 binaries inside the application sandbox's persistent storage, preventing external unauthorized apps from mutating them.

---

## ⚡ Performance Standards

- **Reactivity Optimization**: Use Computed providers (`filteredSoundsProvider`) to process list sorting and filtering reactively, preventing unnecessary widget rebuilds.
- **Asynchronous Flow**: Support standard `AsyncValue` or custom loading/error states for every network request or disk load.
- **Resource Management**: Properly dispose of all players, controllers, listeners, and file streams inside `ref.onDispose` to prevent resource/file descriptor leaks.
