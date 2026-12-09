import 'dart:io';
import 'package:scaffold_core/scaffold_core.dart';

int _passed = 0;
int _failed = 0;

void _test(String name, void Function() body) {
  try {
    body();
    _passed++;
    stdout.writeln('✓ $name');
  } catch (e, st) {
    _failed++;
    stderr.writeln('✖ $name\n  $e\n  $st');
  }
}

void _expect(bool condition, String message) {
  if (!condition) {
    throw AssertionError(message);
  }
}

void _withTempDir(void Function(Directory tmp) fn) {
  final tmp = Directory.systemTemp.createTempSync('scaffold_core_test_');
  try {
    fn(tmp);
  } finally {
    tmp.deleteSync(recursive: true);
  }
}

void main() {
  _test('sc --version returns exit code 0', () {
    final code = runCli(['--version']);
    _expect(code == 0, 'Expected exit code 0, got $code');
  });

  _test('sc init generates small (MVVM + Provider + basic) project', () {
    _withTempDir((tmp) {
      final outDir = '${tmp.path}/small_app';
      final code = runCli([
        'init',
        outDir,
        '--name',
        'small_app',
        '--scale',
        'small',
        '--security',
        'basic',
        '--ai',
        'cursor',
      ]);
      _expect(code == 0, 'Expected exit code 0, got $code');
      _expect(
        File('$outDir/lib/viewmodels/home_viewmodel.dart').existsSync(),
        'Missing home_viewmodel.dart',
      );
      _expect(File('$outDir/.cursorrules').existsSync(), 'Missing .cursorrules');
      _expect(!File('$outDir/AGENTS.md').existsSync(), 'Unexpected AGENTS.md');
      _expect(
        !File('$outDir/.github/workflows/security-ci.yml').existsSync(),
        'Unexpected security-ci.yml for basic level',
      );
    });
  });

  _test('sc init generates medium (Feature-First + Riverpod + standard) with 100/100 audit', () {
    _withTempDir((tmp) {
      final outDir = '${tmp.path}/medium_app';
      final code = runCli([
        'init',
        outDir,
        '--name',
        'medium_app',
        '--scale',
        'medium',
        '--security',
        'standard',
        '--ai',
        'all',
      ]);
      _expect(code == 0, 'Expected exit code 0, got $code');
      _expect(
        File('$outDir/lib/features/home/presentation/home_controller.dart')
            .existsSync(),
        'Missing home_controller.dart',
      );
      _expect(
        File('$outDir/lib/core/network/secure_http_client.dart').existsSync(),
        'Missing secure_http_client.dart',
      );
      _expect(
        File('$outDir/.github/workflows/security-ci.yml').existsSync(),
        'Missing security-ci.yml',
      );

      _expect(
        File('$outDir/.agents/skills/add-feature/SKILL.md').existsSync(),
        'Missing add-feature SKILL.md',
      );
      _expect(
        File('$outDir/.agents/skills/project-maintenance/SKILL.md').existsSync(),
        'Missing project-maintenance SKILL.md',
      );
      _expect(
        File('$outDir/.agents/skills/security-review/SKILL.md').existsSync(),
        'Missing security-review SKILL.md',
      );
      final projectContext =
          File('$outDir/PROJECT_CONTEXT.md').readAsStringSync();
      _expect(
        projectContext.contains('medium_app') &&
            projectContext.contains('Riverpod') &&
            projectContext.contains('Feature-First'),
        'PROJECT_CONTEXT.md missing medium project summary',
      );
      final addFeatureContent =
          File('$outDir/.agents/skills/add-feature/SKILL.md').readAsStringSync();
      _expect(
        addFeatureContent.contains('Riverpod') &&
            addFeatureContent.contains('PROJECT_CONTEXT.md'),
        'add-feature SKILL.md should reflect Riverpod and PROJECT_CONTEXT.md',
      );

      final report = auditProject(outDir);
      _expect(report.totalCount == 11, 'Expected 11 audit checks, got ${report.totalCount}');
      _expect(report.score == 100, 'Expected 100/100, got ${report.score}');
    });
  });

  _test('sc init generates large (Clean + BLoC + high) with resilience & 100/100 audit', () {
    _withTempDir((tmp) {
      final outDir = '${tmp.path}/enterprise_app';
      final code = runCli([
        'init',
        outDir,
        '--name',
        'enterprise_app',
        '--scale',
        'large',
        '--security',
        'high',
        '--ai',
        'all',
      ]);
      _expect(code == 0, 'Expected exit code 0, got $code');
      _expect(
        File('$outDir/lib/features/health/presentation/bloc/health_cubit.dart')
            .existsSync(),
        'Missing health_cubit.dart',
      );
      _expect(
        File('$outDir/lib/core/security/integrity_guard.dart').existsSync(),
        'Missing integrity_guard.dart',
      );
      _expect(
        File('$outDir/scripts/build_release.sh').existsSync(),
        'Missing build_release.sh',
      );
      final projectContextLarge =
          File('$outDir/PROJECT_CONTEXT.md').readAsStringSync();
      _expect(
        projectContextLarge.contains('enterprise_app') &&
            projectContextLarge.contains('Clean Architecture') &&
            projectContextLarge.contains('IntegrityGuard'),
        'PROJECT_CONTEXT.md missing large/high project summary',
      );
      final addFeatureLarge =
          File('$outDir/.agents/skills/add-feature/SKILL.md').readAsStringSync();
      _expect(
        addFeatureLarge.contains('BLoC') && addFeatureLarge.contains('Equatable'),
        'add-feature SKILL.md should reflect BLoC state management rules',
      );

      final report = auditProject(outDir);
      _expect(report.totalCount == 11, 'Expected 11 audit checks, got ${report.totalCount}');
      _expect(report.score == 100, 'Expected 100/100, got ${report.score}');
    });
  });

  _test('sc audit detects insecure patterns in an unhardened Flutter project', () {
    _withTempDir((tmp) {
      Directory('${tmp.path}/lib').createSync(recursive: true);
      File('${tmp.path}/pubspec.yaml').writeAsStringSync(
        'name: insecure_app\ndependencies:\n  flutter:\n    sdk: flutter\n',
      );
      File('${tmp.path}/lib/main.dart').writeAsStringSync('''
void main() {
  const apiKey = "sk_live_1234567890abcdef";
  const url = "http://insecure.example.com/api";
  print(apiKey);
}
''');

      final report = auditProject(tmp.path);
      _expect(
        report.score < 30,
        'Expected low score for insecure app, got ${report.score}',
      );
      final failedIds =
          report.checks.where((c) => !c.passed).map((c) => c.id).toSet();
      _expect(failedIds.contains('MASVS-STORAGE-1'), 'Missed MASVS-STORAGE-1');
      _expect(failedIds.contains('MASVS-STORAGE-3'), 'Missed MASVS-STORAGE-3');
      _expect(failedIds.contains('MASVS-NETWORK-1'), 'Missed MASVS-NETWORK-1');
      _expect(failedIds.contains('MASVS-PRIVACY-1'), 'Missed MASVS-PRIVACY-1');
      _expect(failedIds.contains('AI-GUARD-1'), 'Missed AI-GUARD-1');
      _expect(failedIds.contains('AI-GUARD-2'), 'Missed AI-GUARD-2');
      _expect(failedIds.contains('AI-GUARD-3'), 'Missed AI-GUARD-3');
    });
  });

  stdout.writeln('\nSummary: $_passed passed, $_failed failed');
  if (_failed > 0) {
    exitCode = 1;
  }
}
