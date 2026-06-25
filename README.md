# Flutter State Management Showcase — 10 Techniques 🚀

A premium, production-grade Flutter application demonstrating **10 different state management techniques** across two distinct paradigms:
1. **Counter Demo** (local state increments, decrements, and resets).
2. **REST API CRUD Demo** (GET all, GET one, POST, PUT, and DELETE using a mock JSONPlaceholder API).

Static analysis status: **`No issues found!`** ✅

---

## 🗂️ Table of Contents
1. [Techniques Showcase](#-techniques-showcase)
2. [Project Architecture](#-project-architecture)
3. [Setup & Installation](#-setup--installation)
4. [How to Run](#-how-to-run)
5. [Code Generation (MobX)](#-code-generation-mobx)
6. [Static Analysis](#-static-analysis)

---

## 💎 Techniques Showcase

The app implements the same features using **4 built-in Flutter primitives** and **6 industry-standard packages**:

| # | Technique | Category | Key API | Target Use Case |
|---|---|---|---|---|
| **1** | **setState** | Built-in | `StatefulWidget` / `setState` | Local, ephemeral page-level state. |
| **2** | **InheritedWidget** | Built-in | `InheritedWidget` / `dependOnInheritedWidgetOfExactType` | Propagating data down a widget sub-tree without prop drilling. |
| **3** | **ChangeNotifier** | Built-in | `ChangeNotifier` / `ListenableBuilder` | Reusable controllers with selective rebuilding. |
| **4** | **ValueNotifier** | Built-in | `ValueNotifier<T>` / `ValueListenableBuilder` | Lightweight single-value reactive state. |
| **5** | **Provider** | Package | `ChangeNotifierProvider` / `context.watch` | Simple, clean Dependency Injection (DI) & state propagation. |
| **6** | **BLoC** | Package | `Bloc` / `BlocBuilder` / `sealed class Events` | Strict unidirectional architecture converting events to state streams. |
| **7** | **Riverpod** | Package | `Notifier` / `NotifierProvider` / `ConsumerWidget` | Modern, compile-safe global provider context without BuildContext. |
| **8** | **GetX** | Package | `GetxController` / `Rx<T>` / `Obx` | Extremely direct reactive state management + zero-context DI. |
| **9** | **MobX** | Package | `@observable` / `@action` / `Observer` | Transparent reactive programming wrapping mutations. |
| **10**| **Redux** | Package | `Store` / `Reducer` / `StoreConnector` / `Actions` | Unidirectional app state mapping via pure reducer composition. |

---

## 🏗️ Project Architecture

```
lib/
├── core/
│   └── app_theme.dart                 # Centralized dark-mode design system and gradients
├── shared/
│   ├── models/
│   │   ├── counter_model.dart         # Immutable data model for Counter state
│   │   ├── post_model.dart            # Immutable model for Posts API
│   │   └── api_state.dart             # Typed async state wrapper for API lifecycle
│   ├── services/
│   │   └── api_service.dart           # Centralized REST API client (GET, POST, PUT, DELETE)
│   └── widgets/
│       ├── nav_drawer.dart            # Sidebar drawer mapping all 20 pages
│       ├── technique_card.dart        # Unified counter interface card
│       └── api_widgets.dart           # Unified API interface widgets (Badge, Panel, Buttons)
└── features/                          # Each feature folder contains:
    ├── set_state/                     # Counter page + API page
    ├── inherited_widget/              # Counter scope + API page
    ├── change_notifier/               # Counter notifier + API page
    ├── value_notifier/                # Counter page + API page
    ├── provider/                      # Provider controllers + pages
    ├── bloc/                          # BLoC classes, events, states + pages
    ├── riverpod/                      # Riverpod notifier files + pages
    ├── getx/                          # GetX controller files + pages
    ├── mobx/                          # MobX store files + pages
    └── redux/                         # Redux states, action files, reducer files + pages
```

---

## ⚙️ Setup & Installation

### Prerequisites
- Flutter SDK (version **`>=3.3.0`** recommended)
- Android Studio / VS Code / IntelliJ
- Active internet connection (for packages fetch & API calls)

### Clone & Retrieve Dependencies
1. Navigate to the project root directory:
   ```powershell
   cd d:\mahendra\statemanagement
   ```
2. Fetch the required pub dependencies (including `provider`, `flutter_bloc`, `flutter_riverpod`, `get`, `flutter_mobx`, `flutter_redux`, and `http`):
   ```powershell
   flutter pub get
   ```

---

## 🏃 How to Run

### Run the Dev Server / Emulator
To start the application on your connected device or simulator:
```powershell
flutter run
```
Use the **☰ Hamburger Icon** in the AppBar to open the drawer and switch between:
- **Counter demo** for any technique.
- **CRUD API demo** (GET All, GET One, POST, PUT, DELETE) for any technique.

---

## 🛠️ Code Generation (MobX)

The MobX technique uses code generation to build the reactive store classes. The generated files (`counter_store.g.dart` and `mobx_api_store.g.dart`) are already checked in. If you edit any MobX store, regenerate them using:

```powershell
dart run build_runner build --delete-conflicting-outputs
```

---

## 🔍 Static Analysis

This project follows strict clean-code guidelines, meaning it contains **zero analyzer warnings, deprecated API usages, or compilation issues**.

To verify the project health:
```powershell
flutter analyze
```
Expected output:
```
Analyzing statemanagement...                                    
No issues found!
```
