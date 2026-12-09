import { STATE_MANAGERS } from '../config.js';

export function buildFlutterCoreTemplates(opts) {
  const { projectName, orgId, scale, architecture, stateManager, securityLevel } = opts;
  const sm = STATE_MANAGERS[stateManager];
  const needsDio = securityLevel === 'standard' || securityLevel === 'high';

  const pubspec = `name: ${projectName}
description: Secure Flutter application scaffolded by ScaffoldCore (sc).
publish_to: 'none'
version: 0.1.0+1

environment:
  sdk: '>=3.4.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
${sm.pubspecDep}
  flutter_secure_storage: ^9.2.2
${needsDio ? '  dio: ^5.7.0\n' : ''}
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0

flutter:
  uses-material-design: true
`;

  const analysisOptions = `# ScaffoldCore Security & Code Quality Linter Rules
include: package:flutter_lints/flutter.yaml

analyzer:
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true
  errors:
    avoid_print: error
    cancel_subscriptions: error
    close_sinks: error
    invalid_use_of_protected_member: error

linter:
  rules:
    - always_declare_return_types
    - avoid_dynamic_calls
    - avoid_print
    - avoid_web_libraries_in_flutter
    - cancel_subscriptions
    - close_sinks
    - prefer_const_constructors
    - prefer_final_fields
    - prefer_final_locals
    - unawaited_futures
    - use_build_context_synchronously
`;

  const gitignore = `# Flutter & Dart
.dart_tool/
.packages
build/
.flutter-plugins
.flutter-plugins-dependencies

# Secrets & Environment (OWASP MASVS-STORAGE)
.env
.env.*
!.env.example
*.jks
*.keystore
*.p12
*.pem
key.properties
google-services.json
GoogleService-Info.plist

# IDE & OS
.idea/
.vscode/
.DS_Store
`;

  const envExample = `# Copy to .env or pass via --dart-define-from-file=.env (NEVER commit real secrets)
APP_ENV=development
API_BASE_URL=https://api.example.com/v1
${securityLevel === 'high' ? 'CERT_SHA256_FINGERPRINT=REPLACE_WITH_YOUR_SERVER_SHA256_FINGERPRINT\n' : ''}`;

  const projectReadme = `# ${projectName}

> Generated with **ScaffoldCore (\`sc\`)** — AI-Assisted Flutter Base Repository & Security Framework.

## Configuration Summary

| Setting | Value |
| --- | --- |
| Package ID | \`${orgId}.${projectName}\` |
| Project Scale | \`${scale}\` |
| Architecture | \`${architecture}\` |
| State Management | \`${stateManager}\` |
| OWASP MASVS Security Level | \`${securityLevel}\` |

## Quick Start

\`\`\`bash
flutter pub get
flutter analyze
flutter run --dart-define-from-file=.env.example
\`\`\`

${
  securityLevel === 'high'
    ? `## Secure Release Build (Obfuscation + Split Debug Info)

\`\`\`bash
./scripts/build_release.sh
\`\`\`
`
    : ''
}
## Security & AI Guidelines

See \`SECURITY_RULES.md\` and the generated AI guardrail files before using any AI coding assistant on this repository.
`;

  const metadataJson = JSON.stringify(
    {
      generator: 'ScaffoldCore',
      cli: 'sc',
      generatedAt: new Date().toISOString(),
      projectName,
      packageId: `${orgId}.${projectName}`,
      scale,
      architecture,
      stateManager,
      securityLevel,
      aiAssistant: opts.aiAssistant,
    },
    null,
    2
  ) + '\n';

  return {
    'pubspec.yaml': pubspec,
    'analysis_options.yaml': analysisOptions,
    '.gitignore': gitignore,
    '.env.example': envExample,
    'README.md': projectReadme,
    'scaffoldcore.json': metadataJson,
  };
}
