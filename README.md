# 🚀 Super App (Flutter Monorepo)

A highly scalable, production-ready **Flutter Monorepo** project structure managed with [Melos](https://melos.invertase.dev/). This project is built with modularity, scalability, and code separation in mind, isolating features, core infrastructure, shared utilities, and developer configurations.

---

## 📂 Monorepo Architecture & Directory Structure

The workspace is organized into **apps** (entry points/deployment targets) and **packages** (reusable components, features, and core libraries).

```text
super-app/
├── apps/
│   └── main_app/                  # Primary Flutter app entry point (handles App initialization, Routing, DI composition)
└── packages/
    ├── core/                      # Infrastructure & foundational modules
    │   ├── core_api/              # REST/GraphQL API clients, interceptors, and network configurations
    │   ├── core_config/           # Environment configurations, feature flags, global constants
    │   ├── core_storage/          # Local storage (Secure Storage, Hive, Shared Preferences wrappers)
    │   ├── core_ui/               # Design system: foundations, core widgets, theme tokens (colors, typography)
    │   └── core_utils/            # Extension methods, helper functions, formatters
    │
    ├── dev/                       # Developer-only & testing tools
    │   └── demo_mode/             # Mock data providers, fake API modes, and debug-only screens
    │
    ├── features/                  # Domain-driven feature modules (independent and isolated)
    │   ├── auth/                  # Authentication & authorization logic (Login, OTP, registration, etc.)
    │   └── home/                  # Home dashboard, landing screens, and core navigation structure
    │
    └── shared/                    # Shares models & global widgets used across features
        ├── shared_models/         # Common domain entities (e.g., User, Session, Common Errors)
        └── shared_test/           # Shared unit and widget testing mock objects and utilities
```

---

## 🏗️ Architecture Design Patterns

Each feature package (under `packages/features/`) adheres strictly to **Clean Architecture** principles to separate concerns and ensure testability:

1. **Presentation Layer (`presentation/`)**: Widgets, pages, and state management controllers (e.g., Bloc, Cubit, or Riverpod).
2. **Domain Layer (`domain/`)**: Pure business logic containing **Entities**, **Use Cases**, and interfaces for **Repositories**.
3. **Data Layer (`data/`)**: Implementations of repositories, local/remote **Data Sources**, and data models/DTOs (Data Transfer Objects).
4. **Dependency Injection (`di/`)**: Each module exports its own dependency registry (e.g., using `injectable` / `get_it`) to allow modular composition in `main_app`.
5. **Localization (`l10n/`)**: Component-level translations for multilingual support.

---

## 🛠️ System Prerequisites

Ensure you have the following installed on your machine:

1. **Flutter SDK**: Recommended version is `3.38.0` (as defined in `apps/main_app/.fvmrc`).
2. **FVM (Flutter Version Manager)** (Recommended): Manages local project-specific Flutter SDKs.
   - Install FVM: `dart pub global activate fvm`
3. **Melos**: A tool for managing Flutter/Dart monorepos with multiple packages.
   - Install Melos globally: `dart pub global activate melos`
   - Make sure your global pub cache bin directory is in your shell `PATH`:
     - macOS/Linux: `~/.pub-cache/bin` or `~/Library/Application Support/pub-cache/bin`
     - Windows: `%USERPROFILE%\AppData\Local\Pub\Cache\bin`

---

## ⚙️ Installation & Workspace Setup

Follow these steps to get your local environment running:

### 1. Clone the Repository
```bash
git clone <repository-url>
cd super-app
```

### 2. Configure Flutter SDK via FVM
Make sure you have the exact Flutter SDK version downloaded and linked:
```bash
# Inside super-app directory
fvm install
```

### 3. Bootstrap the Workspace
Bootstrapping installs all package dependencies and links local package references internally, allowing them to import each other correctly.
```bash
dart run melos bootstrap
```
*(Alternative)*: If Melos is in your PATH, you can run:
```bash
melos bootstrap
```

### 4. Code Generation (Build Runner)
Generate code for all packages (freezed models, JSON serializables, DI modules, etc.):
```bash
dart run melos run gen
```

---

## ⌨️ Developer Workflow & Melos Scripts

We use defined Melos scripts inside [melos.yaml](file:///Users/pilot/Workspace/Kalog/super-app/melos.yaml) to run operations concurrently across all packages.

| Command | Description |
| :--- | :--- |
| **Workspace Management** | |
| `dart run melos run bootstrap` | Links all packages and runs dependency resolution (`flutter pub get`). |
| `dart run melos run clean` | Cleans build artifacts (`flutter clean`) across all packages. |
| **Code Generation** | |
| `dart run melos run gen` | Runs `build_runner build` on all packages with build runner configurations. |
| `dart run melos run gen:watch` | Watches code changes and generates files dynamically. |
| **Code Quality & CI** | |
| `dart run melos run lint` | Performs static analysis via `flutter analyze` on all packages. |
| `dart run melos run format` | Checks formatting. Fails if files are poorly formatted. |
| `dart run melos run format:fix` | Automatically formats all Dart code to standards. |
| `dart run melos run check` | Full local pipeline: runs `lint`, `format`, and then `test`. |
| **Testing** | |
| `dart run melos run test` | Executes unit and widget tests in all packages. |
| `dart run melos run test:coverage` | Executes tests and generates code coverage HTML/LCOV outputs. |

---

## 📱 Running the Application

### Running with IDEs
- **VS Code**: Open the root directory. Install the recommended extensions (`Flutter`, `Dart`). Select `apps/main_app/lib/main.dart` and press `F5`.
- **Android Studio / IntelliJ**: Import the root directory as a Flutter project. Define a run configuration targeting `apps/main_app/lib/main.dart`.

### Running with CLI
Navigate to the main application folder and execute:
```bash
cd apps/main_app
fvm flutter run
```

---

## 🧪 Testing Guidelines

This project enforces comprehensive unit, widget, and integration testing:

- **Unit/Widget Tests**: Placed under the `test/` directory of each package.
- Run all tests across the workspace:
  ```bash
  dart run melos run test
  ```
- Generate and inspect coverage:
  ```bash
  dart run melos run test:coverage
  ```

---

## ❓ Troubleshooting & FAQs

### Code generation build conflicts
If build runner complains about conflicting outputs, run:
```bash
dart run melos run gen
```
It runs with the `--delete-conflicting-outputs` flag, which cleans up obsolete outputs automatically.

### Package imports cannot resolve
If your IDE displays import errors after adding a package dependency, run `bootstrap` to rebuild symbolic links:
```bash
dart run melos bootstrap
```
Then, restart your IDE's Dart Analysis Server.

### IDE is not using the correct SDK
Ensure your IDE points to the SDK version managed by FVM:
- **VS Code**: Configured automatically via `.vscode/settings.json`.
- **Android Studio**: Go to `Preferences -> Languages & Frameworks -> Flutter` and set the Flutter SDK path to `<project_root>/apps/main_app/.fvm/flutter_sdk`.

### CocoaPods not installed or not in valid state (macOS / iOS)
If you encounter CocoaPods errors when launching the application on iOS simulators/devices:
1. **Install CocoaPods**:
   - Using Homebrew (recommended for Apple Silicon Macs):
     ```bash
     brew install cocoapods
     ```
   - Using Ruby Gems (alternative):
     ```bash
     sudo gem install cocoapods
     ```
2. **If already installed but not found**:
   Ensure your shell PATH includes the directory where CocoaPods is installed. You can check if it's accessible by running:
   ```bash
   pod --version
   ```
3. **Reset iOS build artifacts**:
   ```bash
   cd apps/main_app/ios
   pod repo update
   pod install
   cd ..
   fvm flutter clean
   fvm flutter run
   ```

