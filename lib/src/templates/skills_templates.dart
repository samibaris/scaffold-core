import '../config.dart';

String _featureFolderGuide(ScaffoldOptions opts) {
  switch (opts.architecture) {
    case 'clean':
      return '''```
lib/features/<feature_name>/
├── domain/
│   ├── entities/          # Pure Dart models (no Flutter/Dio imports)
│   ├── repositories/      # Abstract repository contracts
│   └── usecases/          # Single-responsibility business actions
├── data/
│   ├── models/            # JSON DTOs & mappers
│   ├── datasources/       # Remote (SecureHttpClient) & local sources
│   └── repositories/      # Implementations of domain repositories
└── presentation/
    ├── ${opts.stateManager == 'bloc' ? 'bloc/              # Cubit / Bloc + States + Events' : opts.stateManager == 'riverpod' ? 'providers/         # Riverpod Notifiers / Providers' : 'providers/         # ChangeNotifier Providers'}
    ├── pages/             # Screen widgets
    └── widgets/           # Feature-scoped reusable UI components
```''';
    case 'feature_first':
      return '''```
lib/features/<feature_name>/
├── data/
│   ├── <feature_name>_model.dart
│   └── <feature_name>_repository.dart
└── presentation/
    ├── ${opts.stateManager == 'riverpod' ? '<feature_name>_controller.dart   # Riverpod providers/notifiers' : opts.stateManager == 'bloc' ? '<feature_name>_cubit.dart        # BLoC / Cubit state' : '<feature_name>_provider.dart     # ChangeNotifier provider'}
    ├── <feature_name>_screen.dart
    └── widgets/
```''';
    default:
      return '''```
lib/
├── models/<feature_name>_model.dart
├── viewmodels/<feature_name>_viewmodel.dart
└── views/<feature_name>_view.dart
```''';
  }
}

String _stateManagementRules(ScaffoldOptions opts) {
  switch (opts.stateManager) {
    case 'bloc':
      return '''- Use `Cubit` for simple state transitions and `Bloc` (Event/State) for complex multi-step flows.
- Keep state classes immutable (extend `Equatable`) and never mutate state fields in place.
- Scope `BlocProvider` to the lowest common ancestor; avoid global singletons unless truly app-wide.''';
    case 'riverpod':
      return '''- Expose repositories and controllers through typed Riverpod providers (`Provider`, `AsyncNotifierProvider`, `NotifierProvider`).
- Use `ref.watch` inside `build()` with `.select()` for granular rebuilds; use `ref.read` only inside event callbacks.
- Never pass `BuildContext` into providers or repositories.''';
    default:
      return '''- Extend `ChangeNotifier` in ViewModels/Providers and call `notifyListeners()` only when state actually changes.
- Use `context.select` or `Consumer` to limit widget rebuilds; use `context.read` inside button callbacks.
- Always dispose controllers and subscriptions inside `dispose()`.''';
  }
}

String _layerDriftRules(ScaffoldOptions opts) {
  switch (opts.architecture) {
    case 'clean':
      return '''- `domain/` MUST remain pure Dart (zero imports from `package:flutter`, `package:dio`, or `flutter_secure_storage`).
- `presentation/` MUST NOT import `data/datasources/` directly; depend on `domain/` use cases or contracts.''';
    case 'feature_first':
      return '''- Features under `lib/features/<name>/` must not reach into another feature's private `presentation/` widgets; share reusable code via `lib/core/`.
- Keep `presentation/` free of raw `Dio` or `FlutterSecureStorage` calls (delegate to `data/` repositories).''';
    default:
      return '''- `views/` must only render UI and forward user intents to `viewmodels/`; no direct HTTP or storage access in widgets.
- Keep `models/` immutable and free of Flutter widget imports.''';
  }
}

String _stateTestGuide(ScaffoldOptions opts) {
  switch (opts.stateManager) {
    case 'bloc':
      return '- Test every `Cubit`/`Bloc` by asserting emitted state sequences for success and failure paths with mocked use cases/repositories.';
    case 'riverpod':
      return '- Test providers using `ProviderContainer(overrides: [...])` and verify state transitions and disposal cleanly.';
    default:
      return '- Test `ChangeNotifier` ViewModels/Providers by verifying listener notifications and resulting state values with mocked services.';
  }
}

Map<String, String> buildSkillsTemplates(ScaffoldOptions opts) {
  final archInfo = kArchitectures[opts.architecture]!;
  final smInfo = kStateManagers[opts.stateManager]!;
  final secInfo = kSecurityLevels[opts.securityLevel]!;
  final isHigh = opts.securityLevel == 'high';
  final hasDio = opts.securityLevel == 'standard' || isHigh;

  return {
    '.agents/skills/add-feature/SKILL.md': '''---
name: add-feature
description: Standard procedure for adding a new feature or screen in ${opts.projectName} (${archInfo.label} + ${smInfo.label}).
---

# Skill: Add Feature (`${opts.projectName}`)

> **Prerequisite:** Read `PROJECT_CONTEXT.md` first if you have not already done so in this session.

Read this skill **before** creating any new screen, module, or business feature.

## 1. Architectural Contract
- **Scale:** `${opts.scale}`
- **Architecture:** ${archInfo.label}
- **State Management:** ${smInfo.label}
- Do **not** introduce alternative state management libraries or bypass layer boundaries.

## 2. Required Folder & File Layout
${_featureFolderGuide(opts)}

## 3. State Management Rules (${smInfo.label})
${_stateManagementRules(opts)}

## 4. Implementation Order
1. Define immutable data/entity models first.
2. Implement data/repository layer using `SecureStorageService` and ${hasDio ? '`SecureHttpClient`' : 'HTTPS-only clients'} (never call HTTP/storage directly from widgets).
3. Implement state management (`${smInfo.label}`) with explicit loading, data, and error states.
4. Build presentation widgets using `const` constructors wherever possible to minimize rebuilds.
5. Add unit/widget tests under `test/` mirroring the `lib/` path.

## 5. Done Criteria
- Run `flutter analyze` (zero warnings/errors).
- Run `sc audit .` (confirm compliance score remains intact).
''',

    '.agents/skills/security-review/SKILL.md': '''---
name: security-review
description: OWASP mobile security checklist for auth, storage, networking, and sensitive data changes (${secInfo.label}).
---

# Skill: Security Review (`${opts.projectName}`)

> **Prerequisite:** Check active OWASP controls in `PROJECT_CONTEXT.md`.

Read this skill whenever modifying authentication, tokens, local storage, network calls, or user PII.

## 1. Mandatory OWASP Controls (${secInfo.label})
- **Storage:** Never store tokens, passwords, or PII in `SharedPreferences`. Always use `SecureStorageService` (`flutter_secure_storage`).
- **Secrets:** Never hardcode API keys, credentials, or secrets in `.dart` files. Read via `EnvConfig` (`--dart-define`).
- **Networking:** Enforce `https://` only. Never bypass TLS validation (`badCertificateCallback = (_) => true` is forbidden).
- **Logging:** Never use `print()`. Always use `AppLogger` so logs are suppressed in release builds and sensitive fields are redacted.
- **Input Validation:** Validate and sanitize user inputs before sending requests or persisting data.
${isHigh ? '''- **High-Assurance Resilience (L2):** Keep SHA-256 certificate pinning intact in `SecureHttpClient` and invoke `IntegrityGuard.isEnvironmentTrusted()` before critical transactions.
''' : ''}
## 2. Verification Gate
1. Run `sc audit .` and verify **0 FAIL** items.
2. Run `flutter analyze --fatal-infos`.
3. Confirm `.env` and keystore files are ignored in `.gitignore`.
''',

    '.agents/skills/project-maintenance/SKILL.md': '''---
name: project-maintenance
description: Periodic maintenance routine for folder hygiene, architectural drift prevention (${archInfo.label}), and dependency health.
---

# Skill: Project Maintenance (`${opts.projectName}`)

> **Prerequisite:** Compare current folders against the canonical layout in `PROJECT_CONTEXT.md`.

Read this skill during scheduled maintenance, sprint cleanup, or before large refactors.

## 1. Folder & Layer Hygiene (${archInfo.label})
- Verify every file under `lib/` conforms to the **${archInfo.label}** folder structure.
${_layerDriftRules(opts)}
- Detect and remove orphaned widgets, dead code, unused assets, or duplicate utility helpers.

## 2. Dependency & Security Audit
1. Check outdated packages: `flutter pub outdated`.
2. Review third-party `pub.dev` dependencies for maintenance status and security advisories; remove unused dependencies from `pubspec.yaml`.
3. Confirm `analysis_options.yaml` strict rules have not been weakened or bypassed with unjustified `// ignore:` comments.
4. Keep `PROJECT_CONTEXT.md` updated if new core services or top-level modules are introduced.

## 3. Health Report
Run and record:
- `flutter analyze --fatal-infos`
- `flutter test`
- `sc audit .`
''',

    '.agents/skills/api-and-networking/SKILL.md': '''---
name: api-and-networking
description: Secure API integration, DTO mapping, timeout, and error-handling guidelines for Flutter networking.
---

# Skill: API & Networking (`${opts.projectName}`)

> **Prerequisite:** Review core networking setup in `PROJECT_CONTEXT.md`.

Read this skill before adding a new REST/GraphQL endpoint, DTO model, or HTTP interceptor.

## 1. Client & Transport Rules
- ${hasDio ? 'Always use the centralized `SecureHttpClient` (`lib/core/network/secure_http_client.dart`). Do not instantiate raw `Dio()` or `http.Client()` ad-hoc.' : 'Enforce `https://` for all endpoints and configure explicit connect/receive timeouts (<= 15s).'}
- Read base URLs strictly from `EnvConfig.apiBaseUrl`.
- Attach bearer tokens automatically via interceptor using `SecureStorageService`; never log `Authorization` headers.
${isHigh ? '- Preserve certificate pinning configuration (`CERT_SHA256_FINGERPRINT`) for production endpoints.\n' : ''}
## 2. Serialization & Error Handling
- Parse JSON defensively with explicit type checks (no unchecked `dynamic` casts).
- Map transport errors (timeouts, 401/403, 5xx) into typed domain failures; never expose raw stack traces or backend internals in UI error messages.
''',

    '.agents/skills/testing-and-verification/SKILL.md': '''---
name: testing-and-verification
description: Pre-completion verification workflow covering ${smInfo.label} unit tests, widget tests, static analysis, and sc audit.
---

# Skill: Testing & Verification (`${opts.projectName}`)

Read this skill before marking any feature, bugfix, or refactor as complete.

## 1. Test Coverage Expectations (${smInfo.label})
${_stateTestGuide(opts)}
- Every new user-facing screen must have at least one widget test verifying rendering and primary user interaction.
- Security-critical code (token storage, HTTPS enforcement, input validation) must include negative test cases.

## 2. Mandatory Pre-Completion Commands
```bash
flutter analyze --fatal-infos
flutter test
sc audit .
```
Do not claim a task is complete if any of the three checks fail.
''',

    '.agents/skills/release-hardening/SKILL.md': '''---
name: release-hardening
description: Pre-release security hardening (${secInfo.label}) and Flutter performance checklist for Android and iOS builds.
---

# Skill: Release Hardening (`${opts.projectName}`)

Read this skill before producing a staging or production mobile build.

## 1. Security Hardening (${secInfo.label})
- Verify `debugShowCheckedModeBanner: false` and release log suppression (`AppLogger` / no `print()`).
${isHigh ? '''- Build using `./scripts/build_release.sh` (enforces `--obfuscate`, `--split-debug-info`, and `APP_ENV=production`).
- Confirm `CERT_SHA256_FINGERPRINT` is configured for production and `IntegrityGuard.isEnvironmentTrusted()` is active.
''' : '''- Build with code obfuscation and split debug symbols:
  ```bash
  flutter build apk --release --obfuscate --split-debug-info=build/debug-info --dart-define=APP_ENV=production
  ```
'''}
- Confirm Android `AndroidManifest.xml` does not enable `android:usesCleartextTraffic="true"` and iOS `Info.plist` keeps App Transport Security (ATS) enabled.
- Verify no `.env`, keystore (`.jks`), or service account files are tracked in Git.

## 2. Performance Checklist
- Use `const` widgets and granular state selectors (`${smInfo.label}`) to avoid full-tree rebuilds.
- Dispose controllers, streams, and subscriptions cleanly (enforced by `cancel_subscriptions` and `close_sinks` lints).
- Run `sc audit .` and verify a **100/100** compliance score before release.
''',
  };
}
