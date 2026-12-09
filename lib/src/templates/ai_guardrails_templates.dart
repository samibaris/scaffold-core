import '../config.dart';

String _buildTreeSummary(ScaffoldOptions opts) {
  final hasDio = opts.securityLevel == 'standard' || opts.securityLevel == 'high';
  final isHigh = opts.securityLevel == 'high';

  final coreLines = <String>[
    '│   ├── config/env_config.dart          # Compile-time --dart-define config & HTTPS check',
    '│   ├── logging/app_logger.dart         # Release-safe logger with sensitive data redaction',
    if (hasDio)
      '│   ├── network/secure_http_client.dart # Hardened Dio client (HTTPS, timeouts, auth${isHigh ? ', SSL pinning' : ''})',
    '│   └── security/',
    '│       ├── secure_storage_service.dart # Encrypted token/PII storage (flutter_secure_storage)',
    if (isHigh)
      '│       └── integrity_guard.dart        # Runtime root/jailbreak/tamper integrity hook',
  ].join('\n');

  late final String featureLines;
  if (opts.architecture == 'clean') {
    featureLines = '''├── features/<feature>/
│   ├── domain/                         # Pure Dart entities, repository contracts, use cases
│   ├── data/                           # Models/DTOs, data sources, repository implementations
│   └── presentation/                   # ${opts.stateManager == 'bloc' ? 'BLoC/Cubit' : opts.stateManager} state, pages, widgets''';
  } else if (opts.architecture == 'feature_first') {
    featureLines = '''├── features/<feature>/
│   ├── data/                           # Feature models & repositories
│   └── presentation/                   # ${opts.stateManager == 'riverpod' ? 'Riverpod controllers' : opts.stateManager} & screens''';
  } else {
    featureLines = '''├── models/                             # Data models
├── viewmodels/                         # ${opts.stateManager == 'provider' ? 'ChangeNotifier ViewModels (Provider)' : opts.stateManager}
└── views/                              # UI screens''';
  }

  return '''```
${opts.projectName}/
├── PROJECT_CONTEXT.md                  # Single-page AI onboarding summary (READ FIRST)
├── SECURITY_RULES.md                   # OWASP security & architecture rules
├── .agents/skills/                     # 6 cross-tool Agent Skills (SKILL.md)
├── analysis_options.yaml               # Strict Dart analyzer & security lints
├── .env.example                        # Safe environment template (--dart-define)
${hasDio ? '├── .github/workflows/security-ci.yml   # CI gate (Gitleaks + flutter analyze + test)\n' : ''}${isHigh ? '├── scripts/build_release.sh            # Obfuscated release build script\n' : ''}└── lib/
    ├── main.dart                       # Entrypoint & EnvConfig.validate()
    ├── app.dart                        # Root MaterialApp configuration
    ├── core/
$coreLines
    $featureLines
```''';
}

String _buildProjectContextMd(ScaffoldOptions opts) {
  final scaleInfo = kScales[opts.scale]!;
  final archInfo = kArchitectures[opts.architecture]!;
  final smInfo = kStateManagers[opts.stateManager]!;
  final secInfo = kSecurityLevels[opts.securityLevel]!;
  final hasDio = opts.securityLevel == 'standard' || opts.securityLevel == 'high';
  final isHigh = opts.securityLevel == 'high';

  final securityBullets = secInfo.features.map((f) => '- $f').join('\n');

  return '''# Project Context — `${opts.projectName}`

> **AI Session Onboarding Document** — Generated automatically by **ScaffoldCore (`sc`)**.  
> Read this file at the start of every AI session so you do not need the developer to re-explain the architecture, packages, or security posture.

## 1. Selected Configuration
| Parameter | Selection |
| --- | --- |
| **Project Name** | `${opts.projectName}` |
| **Package / Bundle ID** | `${opts.orgId}.${opts.projectName}` |
| **Project Scale** | `${opts.scale}` — ${scaleInfo.label} |
| **Architecture** | `${opts.architecture}` — ${archInfo.label} |
| **State Management** | `${opts.stateManager}` — ${smInfo.label} |
| **OWASP Security Level** | `${opts.securityLevel}` — ${secInfo.label} |
| **AI Guardrail Profile** | `${opts.aiAssistant}` |

## 2. Installed Core Services & Packages
- **State Management:** `${smInfo.label}`
- **Encrypted Storage:** `SecureStorageService` (`flutter_secure_storage`) — mandatory for all tokens & PII.
- **Configuration:** `EnvConfig` (`--dart-define`) — mandatory for all endpoints & secrets.
- **Logging:** `AppLogger` — suppresses logs in release builds and masks sensitive keywords.
${hasDio ? '- **Networking:** `SecureHttpClient` (`dio`) — enforces HTTPS, 15s timeouts, and automatic bearer token injection.\n' : ''}${isHigh ? '- **Resilience:** `IntegrityGuard` + `scripts/build_release.sh` (code obfuscation & split debug symbols) + SHA-256 certificate pinning hook.\n' : ''}
## 3. Active OWASP Security Controls
$securityBullets

## 4. Application Structure
${_buildTreeSummary(opts)}

## 5. How AI Assistants Must Work on This Repo
1. Always follow the **${archInfo.label}** boundaries and use **${smInfo.label}** exclusively.
2. Before performing any specialized task, read the matching skill under `.agents/skills/`:
   - New feature/screen → `.agents/skills/add-feature/SKILL.md`
   - Auth/storage/security change → `.agents/skills/security-review/SKILL.md`
   - Cleanup/refactor/dependencies → `.agents/skills/project-maintenance/SKILL.md`
   - New API endpoint/DTO → `.agents/skills/api-and-networking/SKILL.md`
   - Before finishing any task → `.agents/skills/testing-and-verification/SKILL.md`
   - Release build preparation → `.agents/skills/release-hardening/SKILL.md`
3. Run `flutter analyze` and `sc audit .` before concluding work.
''';
}

Map<String, String> buildAiGuardrailTemplates(ScaffoldOptions opts) {
  final archInfo = kArchitectures[opts.architecture]!;
  final smInfo = kStateManagers[opts.stateManager]!;
  final secInfo = kSecurityLevels[opts.securityLevel]!;

  final highSection = opts.securityLevel == 'high'
      ? '''6. **High-Assurance Resilience (MASVS-RESILIENCE):**
   - Preserve certificate pinning in `SecureHttpClient`.
   - Invoke `IntegrityGuard.isEnvironmentTrusted()` before sensitive transactions.
   - Use `./scripts/build_release.sh` for obfuscated release builds.
'''
      : '';

  final rulesContent = '''# AI Coding Security & Architecture Guardrails (${opts.projectName})

> Generated by **ScaffoldCore (`sc`)**. Every AI coding assistant and human developer MUST obey these rules.

## 0. Session Bootstrap (READ FIRST)
- At the start of every session, read `PROJECT_CONTEXT.md` to understand the project scale, folder layout, installed services, and active OWASP controls without asking the user to repeat them.

## 1. Architectural Boundaries
- **Project Scale:** `${opts.scale}`
- **Architecture:** ${archInfo.label}
- **State Management:** ${smInfo.label}
- Do NOT introduce alternative state management libraries (e.g., GetX, MobX) or bypass layer boundaries.
- Keep UI widgets free of direct HTTP calls, raw storage access, or business logic.

## 2. OWASP Security Rules (${secInfo.label})
1. **No Hardcoded Secrets (MASVS-STORAGE):**
   - NEVER hardcode API keys, JWT tokens, passwords, or private URLs in `.dart` files.
   - Always read secrets/endpoints via `EnvConfig` (`--dart-define`).
2. **Encrypted Local Storage (MASVS-STORAGE):**
   - NEVER store tokens, session IDs, or personal data in `SharedPreferences`.
   - Always use `SecureStorageService` (`flutter_secure_storage`).
3. **Secure Networking (MASVS-NETWORK):**
   - NEVER use plain `http://` URLs. Enforce `https://` only.
   - Do NOT disable TLS certificate verification (`badCertificateCallback = (_) => true` is strictly forbidden).
4. **Safe Logging (MASVS-STORAGE / PRIVACY):**
   - NEVER use `print()`. Always use `AppLogger`, which suppresses logs in release builds and masks sensitive fields.
5. **Static Analysis & Code Hygiene (MASVS-CODE):**
   - All generated code MUST pass `flutter analyze` with zero errors under `analysis_options.yaml`.
   - Validate and sanitize all user inputs before network transmission or local persistence.
$highSection
## 3. Cross-Tool Agent Skills (Single Source of Truth)
Before executing any task below, ALL AI coding assistants (Cursor, GitHub Copilot, Claude Code, Antigravity, Codex, etc.) MUST read the corresponding skill file:

| Task / Trigger | Mandatory Skill File |
| --- | --- |
| Adding a new screen or business feature | `.agents/skills/add-feature/SKILL.md` |
| Auth, storage, API, or sensitive data changes | `.agents/skills/security-review/SKILL.md` |
| Periodic cleanup, refactor, or dependency check | `.agents/skills/project-maintenance/SKILL.md` |
| Adding REST/GraphQL endpoints or DTOs | `.agents/skills/api-and-networking/SKILL.md` |
| Before marking any task complete | `.agents/skills/testing-and-verification/SKILL.md` |
| Preparing a staging/production mobile build | `.agents/skills/release-hardening/SKILL.md` |

## 4. Mandatory Verification Before Completing Any Task
- Run `flutter analyze` and confirm zero security lint errors.
- Run `sc audit .` to verify OWASP and AI-guardrail compliance.
''';

  final files = <String, String>{
    'PROJECT_CONTEXT.md': _buildProjectContextMd(opts),
    'SECURITY_RULES.md': rulesContent,
  };

  if (opts.aiAssistant == 'all' || opts.aiAssistant == 'claude') {
    files['AGENTS.md'] = rulesContent;
  }
  if (opts.aiAssistant == 'all' || opts.aiAssistant == 'cursor') {
    files['.cursorrules'] = rulesContent;
  }
  if (opts.aiAssistant == 'all' || opts.aiAssistant == 'copilot') {
    files['.github/copilot-instructions.md'] = rulesContent;
  }

  return files;
}
