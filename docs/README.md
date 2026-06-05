# EchoBoard Documentation

Welcome to the official documentation for **EchoBoard**, a premium, serverless soundboard application built using Flutter. This app targets Windows, Android, and iOS, allowing users to play, organize, download, and customize audio clips.

## Document Directory Map

The documentation is organized into three main categories:

### 1. Design & Milestones
Located in [docs/design_docs](file:///d:/lab/projects/echoboard/docs/design_docs/):
- **[Milestones & Roadmap](file:///d:/lab/projects/echoboard/docs/design_docs/milestones.md)**: Detailed phase-by-phase deliverables, features, and release plan.
- **[Milestone Summary](file:///d:/lab/projects/echoboard/docs/design_docs/milestone_summary.md)**: High-level overview of progress, timeline, and deliverables status.

### 2. Technical Knowledge Base
Located in [docs/knowledge_base](file:///d:/lab/projects/echoboard/docs/knowledge_base/):
- **[Architecture & Folder Structure](file:///d:/lab/projects/echoboard/docs/knowledge_base/architecture.md)**: Details of the Feature-First layered Clean Architecture.
- **[State Management with Riverpod](file:///d:/lab/projects/echoboard/docs/knowledge_base/state_management.md)**: Explains Riverpod Generator (v3) notifier class implementations, functional providers, and computed selectors.
- **[Local Storage & Audio Caching](file:///d:/lab/projects/echoboard/docs/knowledge_base/local_storage.md)**: Explains persistent audio storage, relative paths, and SharedPreferences.
- **[On-Device Scraper & Scraping Mechanism](file:///d:/lab/projects/echoboard/docs/knowledge_base/scraping_mechanism.md)**: Deep-dive into HTML parsing for fetching links directly from MyInstants.com.
- **[Windows Accessibility & AXTree Synchronization](file:///d:/lab/projects/echoboard/docs/knowledge_base/accessibility_bridge_windows.md)**: Documents the Windows AXTree accessibility bridge sync desynchronization issues and resolutions using ExcludeSemantics.

---

## Architecture Overview

EchoBoard follows a **Feature-First Clean Architecture** approach, separating details by features, and layers:
- **Domain**: Pure Dart models defining entities.
- **Data**: Data sources, caching repositories, and API clients.
- **Presentation**: UI widgets, screens, and Riverpod controller/notifier classes.

```mermaid
graph TD
    UI[Widgets & Views] -->|ref.watch| Controllers[Riverpod Controllers]
    Controllers -->|ref.read| Repositories[Data Repositories]
    Repositories -->|Local I/O| DiskCache[Device Disk Cache]
    Repositories -->|Network HTTP| Scraper[MyInstants Scraper]
```
