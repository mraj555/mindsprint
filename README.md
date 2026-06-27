# MindSprint

A multiple-choice quiz application built with Flutter and **Clean Architecture**. Users answer timed questions, track their score in real time, and view a percentage-based result at the end.

> **Note:** This complete app was built using **Cursor AI IDE** — without writing any line of code manually.

---

## Tech Stack

| Category | Technology | Purpose |
|---|---|---|
| **Framework** | Flutter (SDK) | Cross-platform UI and app runtime |
| **Language** | Dart `^3.12.1` | Application logic with full null safety |
| **UI Toolkit** | Material Design 3 | Screens, widgets, navigation, theming |
| **State Management** | `ChangeNotifier` (built-in) | Quiz state, timer, score — no third-party packages |
| **Navigation** | Named routes (`MaterialApp.onGenerateRoute`) | Splash → Home → Quiz → Result flow |
| **Async / Timer** | `dart:async` (`Future`, `Timer`) | Question loading delay, 15-second countdown |
| **Testing** | `flutter_test` | Unit tests for models and quiz data |
| **Linting** | `flutter_lints` | Static analysis and code quality |
| **Icons** | `cupertino_icons` | Supplementary icon set |

### Intentionally Not Used

- **No third-party state management** — Provider, Riverpod, Bloc, GetX, etc. are excluded by design.
- **No network layer** — Questions are served from a local static data source.
- **No local database** — No Hive, SQLite, or SharedPreferences in the current version.

---

## Architecture Overview

The project follows **Clean Architecture** with three primary layers. Dependencies always point **inward**: Presentation → Domain ← Data.

```
┌─────────────────────────────────────────────────────────────┐
│                      PRESENTATION                           │
│  Screens · Widgets · QuizController (ChangeNotifier)       │
└──────────────────────────┬──────────────────────────────────┘
                           │ uses
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                        DOMAIN                               │
│  Entities · Repository contracts · Use cases                │
│  (pure Dart — no Flutter imports)                           │
└──────────────────────────▲──────────────────────────────────┘
                           │ implements
┌──────────────────────────┴──────────────────────────────────┐
│                         DATA                                │
│  Models · Data sources · Repository implementations         │
└─────────────────────────────────────────────────────────────┘

         ┌──────────────────────────────────────┐
         │              CORE                     │
         │  Constants · Theme · Routes           │
         │  (shared across all layers)           │
         └──────────────────────────────────────┘
```

### Layer Responsibilities

| Layer | Responsibility | Knows About |
|---|---|---|
| **Domain** | Business rules and abstractions | Nothing outside itself |
| **Data** | Fetching and mapping raw data into domain entities | Domain contracts |
| **Presentation** | UI rendering and user interaction | Domain entities & use cases |
| **Core** | App-wide constants, theme, and route names | Nothing layer-specific |

### Dependency Injection

Dependencies are wired manually in `lib/injection.dart` — no service-locator packages.

```
QuizLocalDataSourceImpl
        │
        ▼
QuizRepositoryImpl  ──implements──▶  QuizRepository (abstract)
        │
        ▼
GetQuestions (use case)
        │
        ▼
QuizController (ChangeNotifier)
        │
        ▼
QuizScreen / ResultScreen (UI)
```

---

## Application Flow

### Navigation Map

```
SplashScreen  ──(2s delay)──▶  HomeScreen
                                   │
                            [Start Quiz]
                                   │
                                   ▼
                              QuizScreen  ──(all questions done)──▶  ResultScreen
                                   ▲                                      │
                                   │                              [Restart Quiz]
                                   └──────────────────────────────────────┘
```

| Route | Constant | Screen | Entry Condition |
|---|---|---|---|
| `/` | `AppRoutes.splash` | `SplashScreen` | App launch (initial route) |
| `/home` | `AppRoutes.home` | `HomeScreen` | After splash timeout |
| `/quiz` | `AppRoutes.quiz` | `QuizScreen` | "Start Quiz" or "Restart Quiz" |
| `/result` | `AppRoutes.result` | `ResultScreen` | Quiz completed; receives `QuizResult` as route argument |

Route registration lives in `lib/app.dart` inside `_onGenerateRoute`.

### Quiz Lifecycle (State Machine)

`QuizController` drives the quiz through these states (`QuizStatus` enum):

```
initial ──beginQuiz()──▶ loading ──loadQuestions()──▶ active
                                                          │
                              ┌───────────────────────────┤
                              │                           │
                         goToNextQuestion()          timer expires
                              │                           │
                              ▼                           ▼
                         (next question              goToNextQuestion()
                          or completed)                   │
                              │                           │
                              └───────────┬───────────────┘
                                          ▼
                                     completed ──▶ navigate to ResultScreen
```

Key behaviors during the **active** state:

- User must select an option before **Next** is enabled.
- A 15-second timer (`AppConstants.questionTimeSeconds`) counts down per question.
- When time runs out, the question is auto-submitted (unanswered = incorrect).
- Score increments only when the selected option matches `correctOptionIndex`.

---

## Project Structure

```
mindsprint/
├── lib/
│   ├── main.dart                          # Entry point — locks portrait, runs QuizApp
│   ├── app.dart                           # MaterialApp, theme, route table
│   ├── injection.dart                     # Manual dependency wiring
│   │
│   ├── core/                              # Shared, layer-agnostic utilities
│   │   ├── constants/
│   │   │   └── app_constants.dart         # App name, timer duration, splash delay
│   │   ├── theme/
│   │   │   └── app_theme.dart             # Light/dark themes, gradients, colors
│   │   └── routes/
│   │       └── app_routes.dart            # Named route string constants
│   │
│   ├── domain/                            # Business logic (pure Dart)
│   │   ├── entities/
│   │   │   ├── question.dart              # Question entity + isCorrect()
│   │   │   └── quiz_result.dart           # Final score, percentage result object
│   │   ├── repositories/
│   │   │   └── quiz_repository.dart       # Abstract contract: getQuestions()
│   │   └── usecases/
│   │       └── get_questions.dart         # Single-responsibility: fetch all questions
│   │
│   ├── data/                              # Data access and mapping
│   │   ├── models/
│   │   │   └── question_model.dart        # Extends Question; fromJson / toJson
│   │   ├── data/
│   │   │   └── quiz_questions_data.dart   # Static list of 10 questions (raw JSON maps)
│   │   ├── datasources/
│   │   │   └── quiz_local_datasource.dart # Reads from QuizQuestionsData
│   │   └── repositories/
│   │       └── quiz_repository_impl.dart  # Implements QuizRepository
│   │
│   └── presentation/                      # UI layer
│       ├── controllers/
│       │   └── quiz_controller.dart       # ChangeNotifier — quiz state & timer
│       ├── screens/
│       │   ├── splash/
│       │   │   └── splash_screen.dart
│       │   ├── home/
│       │   │   └── home_screen.dart
│       │   ├── quiz/
│       │   │   └── quiz_screen.dart
│       │   └── result/
│       │       └── result_screen.dart
│       └── widgets/
│           ├── gradient_background.dart   # Full-screen gradient wrapper
│           ├── primary_button.dart        # Reusable CTA button
│           ├── option_tile.dart           # Multiple-choice option card
│           └── timer_indicator.dart       # Circular countdown widget
│
└── test/
    └── widget_test.dart                   # Unit tests for QuestionModel & quiz data
```

---

## File-by-File Reference

### Root (`lib/`)

| File | Role | Connected To |
|---|---|---|
| `main.dart` | Bootstraps the app, locks orientation to portrait | `app.dart` |
| `app.dart` | Root widget; owns a single `QuizController` instance for the app lifetime; defines all routes | `injection.dart`, all screens, `AppRoutes`, `AppTheme` |
| `injection.dart` | Factory that builds the dependency chain bottom-up | Data layer → Domain use case → `QuizController` |

### Core (`lib/core/`)

| File | Role | Used By |
|---|---|---|
| `constants/app_constants.dart` | Centralized magic numbers (`questionTimeSeconds = 15`, `splashDurationSeconds = 2`, app name) | `QuizController`, `SplashScreen`, `HomeScreen`, `TimerIndicator` |
| `theme/app_theme.dart` | `ThemeData` for light/dark modes, brand colors, gradient definitions | `app.dart`, all screens and widgets |
| `routes/app_routes.dart` | Route name string constants to avoid hard-coded paths | `app.dart`, all screens that navigate |

### Domain (`lib/domain/`)

| File | Role | Used By |
|---|---|---|
| `entities/question.dart` | Core question shape: `id`, `text`, `options`, `correctOptionIndex`; includes `isCorrect()` helper | `QuestionModel`, `QuizController`, `QuizRepository` |
| `entities/quiz_result.dart` | Immutable result object passed to `ResultScreen` via navigation arguments | `QuizController.buildResult()`, `ResultScreen`, `app.dart` |
| `repositories/quiz_repository.dart` | Abstract interface — defines `Future<List<Question>> getQuestions()` | `GetQuestions`, `QuizRepositoryImpl` |
| `usecases/get_questions.dart` | Thin wrapper calling `_repository.getQuestions()`; keeps controller decoupled from data layer | `QuizController`, `injection.dart` |

### Data (`lib/data/`)

| File | Role | Used By |
|---|---|---|
| `data/quiz_questions_data.dart` | Static `questionsJson` list (10 questions, 4 options each) | `QuizLocalDataSourceImpl` |
| `models/question_model.dart` | Data-layer model extending `Question`; adds `fromJson`, `toJson`, `fromEntity` | `QuizQuestionsData`, tests |
| `datasources/quiz_local_datasource.dart` | Abstract + impl; simulates async fetch with 300 ms delay, returns `List<QuestionModel>` | `QuizRepositoryImpl`, `injection.dart` |
| `repositories/quiz_repository_impl.dart` | Concrete repository; delegates to `QuizLocalDataSource` | `GetQuestions`, `injection.dart` |

**Data flow for loading questions:**

```
QuizQuestionsData.questionsJson
        │  QuestionModel.fromJson()
        ▼
QuizLocalDataSourceImpl.getQuestions()
        ▼
QuizRepositoryImpl.getQuestions()   → returns List<Question>
        ▼
GetQuestions.call()
        ▼
QuizController.loadQuestions()
```

### Presentation — Controller

| File | Role | Used By |
|---|---|---|
| `controllers/quiz_controller.dart` | Central state holder: question index, selected option, score, timer, quiz status. Extends `ChangeNotifier`; UI listens via `addListener` / `setState` | `QuizScreen`, `ResultScreen`, `app.dart`, `injection.dart` |

**Public API surface:**

| Method / Getter | Description |
|---|---|
| `beginQuiz()` | Loads questions on first run; calls `restart()` on subsequent runs |
| `loadQuestions()` | Fetches questions via use case, resets state, starts timer |
| `selectOption(int index)` | Records user's choice for the current question |
| `goToNextQuestion()` | Scores current answer, advances index or completes quiz |
| `restart()` | Resets index, score, and timer without re-fetching data |
| `buildResult()` | Constructs a `QuizResult` entity for the result screen |
| `status`, `score`, `timeRemaining`, `currentQuestion`, `progress`, etc. | Read-only getters consumed by UI |

### Presentation — Screens

| Screen | File | Dependencies | Navigation |
|---|---|---|---|
| **Splash** | `screens/splash/splash_screen.dart` | `AppConstants`, `AppTheme`, `GradientBackground` | Auto → `/home` after 2 seconds |
| **Home** | `screens/home/home_screen.dart` | `AppConstants`, `PrimaryButton`, `GradientBackground` | "Start Quiz" → `/quiz` |
| **Quiz** | `screens/quiz/quiz_screen.dart` | `QuizController` (injected), `OptionTile`, `TimerIndicator`, `PrimaryButton` | On completion → `/result` with `QuizResult` argument |
| **Result** | `screens/result/result_screen.dart` | `QuizResult` (route arg), `QuizController` (for restart) | "Restart Quiz" → `/quiz`; "Back to Home" → `/home` |

### Presentation — Widgets

| Widget | File | Purpose | Used By |
|---|---|---|---|
| `GradientBackground` | `widgets/gradient_background.dart` | Wraps screen content in the app gradient | All four screens |
| `PrimaryButton` | `widgets/primary_button.dart` | Full-width gradient CTA with optional icon and loading state | Home, Quiz, Result screens |
| `OptionTile` | `widgets/option_tile.dart` | Selectable answer card (A/B/C/D letter badge) | Quiz screen |
| `TimerIndicator` | `widgets/timer_indicator.dart` | Circular progress ring showing seconds remaining | Quiz screen header |

---

## How Layers Connect (End-to-End Example)

**User taps "Start Quiz" on HomeScreen:**

1. `HomeScreen` calls `Navigator.pushNamed(AppRoutes.quiz)`.
2. `app.dart` resolves the route and builds `QuizScreen(controller: _quizController)`.
3. `QuizScreen.initState()` registers a listener on `_quizController` and calls `beginQuiz()`.
4. `QuizController.beginQuiz()` → `loadQuestions()` → `GetQuestions.call()`.
5. `GetQuestions` delegates to `QuizRepositoryImpl.getQuestions()`.
6. `QuizRepositoryImpl` calls `QuizLocalDataSourceImpl.getQuestions()`.
7. Data source reads `QuizQuestionsData.questionsJson`, maps each entry through `QuestionModel.fromJson()`.
8. Questions flow back up the chain; controller sets status to `active` and starts the 15-second timer.
9. `QuizScreen` rebuilds via the listener, rendering the current question and option tiles.
10. After the last question, status becomes `completed`; the listener navigates to `ResultScreen` with `buildResult()`.

---

## Testing

Tests live in `test/widget_test.dart` and cover the data layer:

| Test Group | What It Validates |
|---|---|
| `QuestionModel` | `fromJson` parsing, `isCorrect()` logic, `toJson` round-trip |
| `QuizQuestionsData` | Exactly 10 questions, each with 4 options |

Run tests:

```bash
flutter test
```

---

## Extending the App

Common extension points and where to make changes:

| Goal | File(s) to Modify |
|---|---|
| Add new questions | `lib/data/data/quiz_questions_data.dart` |
| Change timer duration | `lib/core/constants/app_constants.dart` |
| Swap local data for an API | Create a new data source implementing `QuizLocalDataSource`, update `injection.dart` |
| Add a new screen | Create under `presentation/screens/`, register route in `app_routes.dart` and `app.dart` |
| Change theme / colors | `lib/core/theme/app_theme.dart` |
| Add new business logic | New use case in `domain/usecases/`, call from `QuizController` |
| Add new entity fields | Update domain entity → model → data source → UI |

---

## Key Design Decisions

1. **Single `QuizController` instance** — Created once in `QuizApp` and shared across Quiz and Result screens so score state persists through navigation and restart works without re-fetching.
2. **Domain entities over models in UI** — Screens and controller work with `Question` and `QuizResult` entities, not `QuestionModel`, keeping the presentation layer independent of data serialization details.
3. **Manual DI in `injection.dart`** — Keeps the dependency graph visible and easy to trace without adding a DI framework.
4. **Built-in state management only** — `ChangeNotifier` + listener pattern in `QuizScreen` avoids external package coupling while still separating UI from business logic.
5. **Named routes with arguments** — `QuizResult` is passed as a navigation argument to `ResultScreen`, keeping the result screen a pure display layer.
