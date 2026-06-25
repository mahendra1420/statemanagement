// =============================================================================
// main.dart
// -----------------------------------------------------------------------------
// Entry point for the Flutter State Management Demo app.
//
// Demonstrates ALL 10 state management techniques:
//
//   BUILT-IN FLUTTER (no external packages):
//   1. setState           — local widget state
//   2. InheritedWidget    — native tree-propagation primitive
//   3. ChangeNotifier     — reactive model with notifyListeners()
//   4. ValueNotifier<T>   — lightweight single-value reactive state
//
//   PACKAGE-BASED:
//   5. Provider           — ChangeNotifierProvider + context.watch
//   6. BLoC               — Event → BLoC → State stream (flutter_bloc)
//   7. Riverpod           — compile-safe DI & NotifierProvider
//   8. GetX               — Rx observables + Get.put DI
//   9. MobX               — @observable + Observer transparent reactivity
//  10. Redux              — Action → Reducer → Store → StoreConnector
//
// Root-level wrappers used here:
//   • ProviderScope (Riverpod) — must wrap the entire app.
//   • StoreProvider (Redux)    — provides the Redux Store to all pages.
//   • GetMaterialApp (GetX)   — optional; using MaterialApp + Get.key works too.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package-level wrappers required at app root
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_redux/flutter_redux.dart';
import 'package:redux/redux.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// -- Core --
import 'core/app_theme.dart';

// -- Built-in technique pages --
import 'features/set_state/set_state_page.dart';
import 'features/inherited_widget/inherited_widget_page.dart';
import 'features/change_notifier/change_notifier_page.dart';
import 'features/value_notifier/value_notifier_page.dart';

// -- Package-based technique pages --
import 'features/provider/provider_page.dart';
import 'features/bloc/bloc_page.dart';
import 'features/riverpod/riverpod_page.dart';
import 'features/getx/getx_page.dart';
import 'features/mobx/mobx_page.dart';
import 'features/redux/redux_page.dart';
import 'features/redux/redux_state.dart';
import 'features/redux/redux_api_reducer.dart';

// -- Built-in technique API pages --
import 'features/set_state/set_state_api_page.dart';
import 'features/inherited_widget/inherited_api_page.dart';
import 'features/change_notifier/change_notifier_api_page.dart';
import 'features/value_notifier/value_notifier_api_page.dart';

// -- Package-based technique API pages --
import 'features/provider/provider_api_page.dart';
import 'features/bloc/bloc_api_page.dart';
import 'features/riverpod/riverpod_api_page.dart';
import 'features/getx/getx_api_page.dart';
import 'features/mobx/mobx_api_page.dart';
import 'features/redux/redux_api_page.dart';

// -- Global Observers / Middleware --
import 'features/bloc/bloc_observer.dart';
import 'features/riverpod/riverpod_observer.dart';
import 'features/redux/redux_middleware.dart';

// -- Debug Inspector --
import 'features/inspector/state_inspector_page.dart';

// -- Shared (route constants) --
import 'shared/widgets/nav_drawer.dart';

// ---------------------------------------------------------------------------
// App Entry Point
// ---------------------------------------------------------------------------

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Make the status bar transparent for an edge-to-edge dark look.
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  // 1. Initialize global BLoC observer
  Bloc.observer = const GlobalBlocObserver();

  // ---------------------------------------------------------------------------
  // Redux Store — created ONCE at startup, lives for the whole app lifetime.
  //
  // Store<S>(reducer, initialState) is the Redux single source of truth.
  // We pass it down via StoreProvider below.
  // ---------------------------------------------------------------------------
  final reduxStore = Store<AppState>(
    rootReducer,                    // Composed root reducer (counter + API)
    initialState: const AppState(), // Initial state (count: 0)
    middleware: [
      reduxLoggingMiddleware,
      reduxCounterPersistenceMiddleware,
    ], // Inject Redux middleware
  );

  // ---------------------------------------------------------------------------
  // ProviderScope — required by Riverpod. Must wrap the ENTIRE app.
  // StoreProvider — required by flutter_redux. Injects the Store into the tree.
  //
  // Wrapping order: ProviderScope > StoreProvider > StateManagementApp
  // ---------------------------------------------------------------------------
  runApp(
    // Riverpod: ProviderScope holds all provider state
    ProviderScope(
      observers: const [GlobalProviderObserver()], // 3. Inject Riverpod logging observer
      child: StoreProvider<AppState>(
        // Redux: StoreProvider makes the Store available via StoreConnector
        store: reduxStore,
        child: const StateManagementApp(),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// StateManagementApp — Root Widget
// ---------------------------------------------------------------------------

/// Root [MaterialApp] that wires up theme and named routes for all 10 techniques.
///
/// Stateless: owns no mutable state — only configuration.
class StateManagementApp extends StatelessWidget {
  const StateManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter State Management — 10 Techniques',
      debugShowCheckedModeBanner: false,

      // -- Theme (defined in core/app_theme.dart) ----------------------------
      theme: buildAppTheme(),

      // -- Initial route -----------------------------------------------------
      initialRoute: AppRoutes.setState,

      // -- Route table — every technique maps to its page -------------------
      routes: {
        // Built-in Flutter state management (Counter)
        AppRoutes.setState:        (_) => const SetStatePage(),
        AppRoutes.inheritedWidget: (_) => const InheritedWidgetPage(),
        AppRoutes.changeNotifier:  (_) => const ChangeNotifierPage(),
        AppRoutes.valueNotifier:   (_) => const ValueNotifierPage(),

        // Package-based state management (Counter)
        AppRoutes.provider:  (_) => const ProviderPage(),
        AppRoutes.bloc:      (_) => const BlocPage(),
        AppRoutes.riverpod:  (_) => const RiverpodPage(),
        AppRoutes.getx:      (_) => const GetxPage(),
        AppRoutes.mobx:      (_) => const MobxPage(),
        AppRoutes.redux:     (_) => const ReduxPage(),

        // Built-in Flutter state management (CRUD API)
        AppRoutes.setStateApi:        (_) => const SetStateApiPage(),
        AppRoutes.inheritedWidgetApi: (_) => const InheritedApiPage(),
        AppRoutes.changeNotifierApi:  (_) => const ChangeNotifierApiPage(),
        AppRoutes.valueNotifierApi:   (_) => const ValueNotifierApiPage(),

        // Package-based state management (CRUD API)
        AppRoutes.providerApi:  (_) => const ProviderApiPage(),
        AppRoutes.blocApi:      (_) => const BlocApiPage(),
        AppRoutes.riverpodApi:  (_) => const RiverpodApiPage(),
        AppRoutes.getxApi:      (_) => const GetxApiPage(),
        AppRoutes.mobxApi:      (_) => const MobxApiPage(),
        AppRoutes.reduxApi:     (_) => const ReduxApiPage(),

        // Debug Dashboard Route
        AppRoutes.inspector:    (_) => const StateInspectorPage(),
      },
    );
  }
}
