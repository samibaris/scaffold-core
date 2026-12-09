# Changelog

## 0.1.0

- Initial Dart CLI release of **ScaffoldCore (`sc`)**.
- Added `sc init` / `sc create` interactive wizard with project scale presets (`small`, `medium`, `large`).
- Added Flutter base repository templates for MVVM + Provider, Feature-First + Riverpod, and Clean Architecture + BLoC.
- Added OWASP MASVS-aligned security layer (`basic`, `standard`, `high`) and AI coding guardrails (`AGENTS.md`, `.cursorrules`, `.github/copilot-instructions.md`, `SECURITY_RULES.md`).
- Added automatic `PROJECT_CONTEXT.md` generation summarizing selected scale, architecture, state management, folder tree, installed services, and active OWASP controls for AI onboarding.
- Added 6 dynamically customized cross-tool Agent Skills under `.agents/skills/*/SKILL.md` (`add-feature`, `security-review`, `project-maintenance`, `api-and-networking`, `testing-and-verification`, `release-hardening`) with skill routing in `AGENTS.md`, `.cursorrules`, and `copilot-instructions.md`.
- Added `sc audit` static security & AI-guardrail/skill/context compliance checker (11 checks, 0–100 scoring).
- Added `sc info` matrix viewer.
