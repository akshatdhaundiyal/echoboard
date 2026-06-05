---
title: Workflow Recipes
description: Detailed step-by-step procedures for repository additions, UI implementation, milestones, and troubleshooting.
---

# Workflow Recipes

Step-by-step guides for common development tasks to ensure consistency and quality.

## 📦 Recipe: Adding a New Data Repository or API Client
1.  **Define Model**: Create the domain model (e.g. inside `lib/features/[feature]/domain/models/`) with `toMap`, `fromMap`, `toJson`, and `fromJson` serialization utilities.
2.  **Repository Interface/Implementation**: Create the repository inside `lib/features/[feature]/data/repositories/`.
3.  **Expose via Riverpod**: Add a functional `@riverpod` annotated provider function in the repository file:
    ```dart
    @riverpod
    MyRepo myRepo(Ref ref) {
      return MyRepo();
    }
    ```
4.  **Generation**: Run `flutter pub run build_runner build` to generate the `.g.dart` file.
5.  **Documentation**: Update relevant design documents and knowledge base articles.

## 🎨 Recipe: Implementing a New UI Feature / Custom Widget
1.  **Component Structure**: Create the UI components using the project's custom styling tokens and reusable layouts (like [GlassCard](file:///d:/lab/projects/soundboard/lib/core/widgets/glass_card.dart)).
2.  **State Integration**: Connect the widget to the state controllers by extending `ConsumerWidget` or `ConsumerStatefulWidget` and reading/watching the generated providers (e.g. `ref.watch(myControllerProvider)`).
3.  **Tactile Feedback**: Add hover transitions, tapping scale changes (`GestureDetector` with custom animated scaling), and active status glow effects.
4.  **Layout Responsiveness**: Test your layouts across varied dimensions (both portrait phone size and landscape desktop size) to verify layout compatibility.
5.  **Clean Analysis**: Verify there are no compiler warnings or deprecation notices (e.g., using `.withValues` instead of `.withOpacity`).

## 🚀 Recipe: Feature Lifecycle & Milestones
1.  **Sync**: Pull the latest code and verify previous tests pass.
2.  **Milestone Setup**: Define milestones in the [Roadmap Doc](file:///d:/lab/projects/soundboard/docs/design_docs/milestones.md) and update the [Milestone Summary](file:///d:/lab/projects/soundboard/docs/design_docs/milestone_summary.md).
3.  **Development Loop**: Follow the `Plan -> Approve -> Execute -> Verify` loop.
4.  **Lessons Learned**: If unique technical bugs occur (e.g., platform-specific filesystem APIs or scraping changes), document them in the `docs/knowledge_base/` directory.

## 🛠 Recipe: Troubleshooting & Code Generation
1.  **Identify**: Check Dart analyzer warnings and errors.
2.  **API Check**: Ensure packages aren't using deprecated APIs (e.g., calling `FilePicker.pickFiles` directly instead of `FilePicker.platform`).
3.  **Clean Build**: If the generated files are out of sync or contain mismatch errors, run:
    ```powershell
    flutter clean
    flutter pub get
    flutter pub run build_runner build --delete-conflicting-outputs
    ```
