import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { auditProject } from '../src/auditor.js';

const BIN = path.resolve(import.meta.dirname, '../bin/sc.js');

function withTempDir(fn) {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'scaffoldcore-test-'));
  try {
    return fn(dir);
  } finally {
    fs.rmSync(dir, { recursive: true, force: true });
  }
}

test('sc --version prints version', () => {
  const out = execFileSync('node', [BIN, '--version'], { encoding: 'utf8' });
  assert.match(out, /scaffoldCore \(sc\) v0\.1\.0/);
});

test('sc init generates small (MVVM + Provider + basic) project', () => {
  withTempDir((tmp) => {
    const outDir = path.join(tmp, 'small_app');
    execFileSync('node', [
      BIN,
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
    assert.ok(fs.existsSync(path.join(outDir, 'lib/viewmodels/home_viewmodel.dart')));
    assert.ok(fs.existsSync(path.join(outDir, '.cursorrules')));
    assert.ok(!fs.existsSync(path.join(outDir, 'AGENTS.md')));
    assert.ok(!fs.existsSync(path.join(outDir, '.github/workflows/security-ci.yml')));
  });
});

test('sc init generates medium (Feature-First + Riverpod + standard) project with 100/100 audit', () => {
  withTempDir((tmp) => {
    const outDir = path.join(tmp, 'medium_app');
    execFileSync('node', [
      BIN,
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
    assert.ok(fs.existsSync(path.join(outDir, 'lib/features/home/presentation/home_controller.dart')));
    assert.ok(fs.existsSync(path.join(outDir, 'lib/core/network/secure_http_client.dart')));
    assert.ok(fs.existsSync(path.join(outDir, '.github/workflows/security-ci.yml')));

    const report = auditProject(outDir);
    assert.equal(report.score, 100);
  });
});

test('sc init generates large (Clean + BLoC + high) project with resilience & pinning', () => {
  withTempDir((tmp) => {
    const outDir = path.join(tmp, 'enterprise_app');
    execFileSync('node', [
      BIN,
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
    assert.ok(fs.existsSync(path.join(outDir, 'lib/features/health/presentation/bloc/health_cubit.dart')));
    assert.ok(fs.existsSync(path.join(outDir, 'lib/core/security/integrity_guard.dart')));
    assert.ok(fs.existsSync(path.join(outDir, 'scripts/build_release.sh')));

    const report = auditProject(outDir);
    assert.equal(report.score, 100);
  });
});

test('sc audit detects insecure patterns in an unhardened Flutter project', () => {
  withTempDir((tmp) => {
    fs.mkdirSync(path.join(tmp, 'lib'), { recursive: true });
    fs.writeFileSync(path.join(tmp, 'pubspec.yaml'), 'name: insecure_app\ndependencies:\n  flutter:\n    sdk: flutter\n');
    fs.writeFileSync(
      path.join(tmp, 'lib/main.dart'),
      `
      void main() {
        const apiKey = "sk_live_1234567890abcdef";
        const url = "http://insecure.example.com/api";
        print(apiKey);
      }
      `
    );

    const report = auditProject(tmp);
    assert.ok(report.score < 30, `Expected low score for insecure app, got ${report.score}`);
    const failedIds = report.checks.filter((c) => !c.passed).map((c) => c.id);
    assert.ok(failedIds.includes('MASVS-STORAGE-1'));
    assert.ok(failedIds.includes('MASVS-STORAGE-3'));
    assert.ok(failedIds.includes('MASVS-NETWORK-1'));
    assert.ok(failedIds.includes('MASVS-PRIVACY-1'));
    assert.ok(failedIds.includes('AI-GUARD-1'));
  });
});
