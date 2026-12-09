import 'dart:io';

class AuditCheck {
  const AuditCheck({
    required this.id,
    required this.category,
    required this.title,
    required this.passed,
    required this.detail,
  });

  final String id;
  final String category;
  final String title;
  final bool passed;
  final String detail;
}

class AuditReport {
  const AuditReport({
    required this.targetDir,
    required this.dartFileCount,
    required this.passedCount,
    required this.totalCount,
    required this.score,
    required this.checks,
  });

  final String targetDir;
  final int dartFileCount;
  final int passedCount;
  final int totalCount;
  final int score;
  final List<AuditCheck> checks;
}

List<File> _walkDartFiles(Directory dir) {
  if (!dir.existsSync()) return const <File>[];
  final result = <File>[];
  for (final entity in dir.listSync(recursive: true, followLinks: false)) {
    if (entity is File && entity.path.endsWith('.dart')) {
      final relative = entity.path.substring(dir.path.length);
      if (relative.contains('${Platform.pathSeparator}.') ||
          relative.contains('${Platform.pathSeparator}build${Platform.pathSeparator}')) {
        continue;
      }
      result.add(entity);
    }
  }
  return result;
}

AuditReport auditProject(String targetDir) {
  final root = Directory(targetDir).absolute;
  if (!root.existsSync()) {
    throw StateError('Klasör bulunamadı: ${root.path}');
  }

  String readIfExists(String relPath) {
    final file = File('${root.path}${Platform.pathSeparator}$relPath');
    return file.existsSync() ? file.readAsStringSync() : '';
  }

  bool exists(String relPath) =>
      File('${root.path}${Platform.pathSeparator}$relPath').existsSync();

  final pubspec = readIfExists('pubspec.yaml');
  final gitignore = readIfExists('.gitignore');
  final analysis = readIfExists('analysis_options.yaml');

  final libDir = Directory('${root.path}${Platform.pathSeparator}lib');
  final dartFiles = _walkDartFiles(libDir);
  final dartContents = [
    for (final f in dartFiles)
      (
        file: f.path.startsWith('${root.path}${Platform.pathSeparator}')
            ? f.path.substring(root.path.length + 1)
            : f.path,
        content: f.readAsStringSync(),
      ),
  ];

  final checks = <AuditCheck>[];

  // 1. MASVS-STORAGE-1: flutter_secure_storage
  final hasSecureStorage = pubspec.contains('flutter_secure_storage');
  checks.add(AuditCheck(
    id: 'MASVS-STORAGE-1',
    category: 'Storage',
    title: 'Şifreli yerel depolama (flutter_secure_storage)',
    passed: hasSecureStorage,
    detail: hasSecureStorage
        ? 'pubspec.yaml içinde flutter_secure_storage tanımlı.'
        : 'flutter_secure_storage eksik; hassas veriler düz metin saklanma riskinde.',
  ));

  // 2. MASVS-STORAGE-2: .env in .gitignore
  final hasEnvIgnore = RegExp(r'^\.env$', multiLine: true).hasMatch(gitignore);
  checks.add(AuditCheck(
    id: 'MASVS-STORAGE-2',
    category: 'Storage',
    title: '.gitignore içinde .env / anahtar koruması',
    passed: hasEnvIgnore,
    detail: hasEnvIgnore
        ? '.env dosyası git takibinden hariç tutulmuş.'
        : '.gitignore içinde .env kuralı bulunamadı.',
  ));

  // 3. MASVS-STORAGE-3: Hardcoded secrets
  final secretRegex = RegExp(
    r'''(api[_-]?key|secret|password|token)\s*[:=]\s*['"][A-Za-z0-9_\-]{12,}['"]''',
    caseSensitive: false,
  );
  final secretHits = [
    for (final d in dartContents)
      if (secretRegex.hasMatch(d.content)) d.file,
  ];
  checks.add(AuditCheck(
    id: 'MASVS-STORAGE-3',
    category: 'Storage',
    title: 'Kaynak kodda sabitlenmiş (hardcoded) gizli anahtar taraması',
    passed: secretHits.isEmpty,
    detail: secretHits.isEmpty
        ? 'lib/ altında sabitlenmiş gizli anahtar tespit edilmedi.'
        : 'Şüpheli sabit anahtar bulundu: ${secretHits.join(', ')}',
  ));

  // 4. MASVS-NETWORK-1: Cleartext HTTP
  final httpRegex = RegExp(
    r'''['"]http://(?!localhost|127\.0\.0\.1)''',
    caseSensitive: false,
  );
  final httpHits = [
    for (final d in dartContents)
      if (httpRegex.hasMatch(d.content)) d.file,
  ];
  checks.add(AuditCheck(
    id: 'MASVS-NETWORK-1',
    category: 'Network',
    title: 'Şifresiz HTTP (cleartext) bağlantı taraması',
    passed: httpHits.isEmpty,
    detail: httpHits.isEmpty
        ? 'Şifresiz http:// uç noktası tespit edilmedi.'
        : 'Güvensiz http:// kullanımı bulundu: ${httpHits.join(', ')}',
  ));

  // 5. MASVS-NETWORK-2: Disabled TLS verification
  final badCertRegex = RegExp(
    r'badCertificateCallback\s*=\s*\([^)]*\)\s*=>\s*true',
    caseSensitive: false,
  );
  final badCertHits = [
    for (final d in dartContents)
      if (badCertRegex.hasMatch(d.content)) d.file,
  ];
  checks.add(AuditCheck(
    id: 'MASVS-NETWORK-2',
    category: 'Network',
    title: 'TLS sertifika doğrulama atlama (badCertificateCallback => true) kontrolü',
    passed: badCertHits.isEmpty,
    detail: badCertHits.isEmpty
        ? 'TLS doğrulama devre dışı bırakılmamış.'
        : 'KRİTİK: Sertifika doğrulaması devre dışı bırakılmış: ${badCertHits.join(', ')}',
  ));

  // 6. MASVS-CODE-1: Strict analysis_options.yaml
  final hasAnalysis = analysis.contains('avoid_print');
  checks.add(AuditCheck(
    id: 'MASVS-CODE-1',
    category: 'Code Quality',
    title: 'Sıkı statik analiz kuralları (analysis_options.yaml + avoid_print)',
    passed: hasAnalysis,
    detail: hasAnalysis
        ? 'analysis_options.yaml güvenlik/kalite kuralları aktif.'
        : 'analysis_options.yaml eksik veya avoid_print kuralı tanımlı değil.',
  ));

  // 7. MASVS-PRIVACY-1: Direct print() usage
  final printRegex = RegExp(r'\bprint\s*\(');
  final printHits = [
    for (final d in dartContents)
      if (printRegex.hasMatch(d.content)) d.file,
  ];
  checks.add(AuditCheck(
    id: 'MASVS-PRIVACY-1',
    category: 'Privacy',
    title: 'Üretimde veri sızdırabilecek print() kullanımı taraması',
    passed: printHits.isEmpty,
    detail: printHits.isEmpty
        ? 'Doğrudan print() çağrısı bulunmadı.'
        : 'print() kullanımı tespit edildi: ${printHits.join(', ')}',
  ));

  // 8. AI-GUARD-1: AI guardrail files
  const aiFiles = [
    'AGENTS.md',
    '.cursorrules',
    '.github/copilot-instructions.md',
    'SECURITY_RULES.md',
  ];
  final presentAiFiles = [
    for (final f in aiFiles)
      if (exists(f)) f,
  ];
  checks.add(AuditCheck(
    id: 'AI-GUARD-1',
    category: 'AI Guardrails',
    title: 'Yapay zeka kod üretim güvenlik kural dosyaları',
    passed: presentAiFiles.isNotEmpty,
    detail: presentAiFiles.isNotEmpty
        ? 'Bulunan AI kural dosyaları: ${presentAiFiles.join(', ')}'
        : 'Hiçbir AI güvenlik kural dosyası (AGENTS.md, .cursorrules vb.) bulunamadı.',
  ));

  // 9. AI-GUARD-2: Cross-tool Agent Skills (.agents/skills/*/SKILL.md)
  const requiredSkills = [
    '.agents/skills/add-feature/SKILL.md',
    '.agents/skills/security-review/SKILL.md',
    '.agents/skills/project-maintenance/SKILL.md',
    '.agents/skills/api-and-networking/SKILL.md',
    '.agents/skills/testing-and-verification/SKILL.md',
    '.agents/skills/release-hardening/SKILL.md',
  ];
  final presentSkills = [
    for (final s in requiredSkills)
      if (exists(s)) s,
  ];
  checks.add(AuditCheck(
    id: 'AI-GUARD-2',
    category: 'AI Guardrails',
    title: 'Yapay zeka yaşam döngüsü skill dosyaları (.agents/skills/)',
    passed: presentSkills.length == requiredSkills.length,
    detail: presentSkills.length == requiredSkills.length
        ? 'Tüm 6 standart skill dosyası mevcut (.agents/skills/).'
        : '${presentSkills.length}/${requiredSkills.length} skill dosyası bulundu; eksik skill tanımları var.',
  ));

  // 10. AI-GUARD-3: AI session onboarding summary (PROJECT_CONTEXT.md)
  final hasProjectContext = exists('PROJECT_CONTEXT.md');
  checks.add(AuditCheck(
    id: 'AI-GUARD-3',
    category: 'AI Guardrails',
    title: 'Yapay zeka proje bağlam özeti (PROJECT_CONTEXT.md)',
    passed: hasProjectContext,
    detail: hasProjectContext
        ? 'PROJECT_CONTEXT.md mevcut; yapay zeka araçları proje yapısını tek dosyadan öğrenebilir.'
        : 'PROJECT_CONTEXT.md bulunamadı; yapay zeka araçları her oturumda bağlam kaybı yaşayabilir.',
  ));

  // 11. DEVSECOPS-1: CI Security pipeline
  final hasCi = exists('.github/workflows/security-ci.yml');
  checks.add(AuditCheck(
    id: 'DEVSECOPS-1',
    category: 'DevSecOps',
    title: 'Otomatik CI güvenlik kapısı (security-ci.yml)',
    passed: hasCi,
    detail: hasCi
        ? 'GitHub Actions güvenlik CI hattı mevcut.'
        : 'Otomatik güvenlik CI iş akışı bulunamadı.',
  ));

  final passedCount = checks.where((c) => c.passed).length;
  final score = ((passedCount / checks.length) * 100).round();

  return AuditReport(
    targetDir: root.path,
    dartFileCount: dartFiles.length,
    passedCount: passedCount,
    totalCount: checks.length,
    score: score,
    checks: checks,
  );
}
