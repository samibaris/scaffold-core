import '../config.dart';

Map<String, String> buildCiTemplates(ScaffoldOptions opts) {
  if (opts.securityLevel == 'basic') {
    return const <String, String>{};
  }

  return const {
    '.github/workflows/security-ci.yml': r'''name: Flutter Security & Quality Gate

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]

jobs:
  security-check:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Secret scanning (Gitleaks)
        uses: gitleaks/gitleaks-action@v2
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}

      - name: Set up Flutter
        uses: subosito/flutter-action@v2
        with:
          channel: 'stable'

      - name: Install dependencies
        run: flutter pub get

      - name: Static analysis (security & lint rules)
        run: flutter analyze --fatal-infos

      - name: Run unit tests
        run: flutter test
''',
  };
}
