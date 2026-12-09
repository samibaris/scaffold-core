export function buildCiTemplates(opts) {
  const { securityLevel } = opts;
  if (securityLevel === 'basic') {
    return {};
  }

  return {
    '.github/workflows/security-ci.yml': `name: Flutter Security & Quality Gate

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
          GITHUB_TOKEN: \${{ secrets.GITHUB_TOKEN }}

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
`,
  };
}
