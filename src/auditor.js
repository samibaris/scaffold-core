import fs from 'node:fs';
import path from 'node:path';

function walkDartFiles(dir, out = []) {
  if (!fs.existsSync(dir)) return out;
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    if (entry.name.startsWith('.') || entry.name === 'build') continue;
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      walkDartFiles(full, out);
    } else if (entry.name.endsWith('.dart')) {
      out.push(full);
    }
  }
  return out;
}

export function auditProject(targetDir) {
  const absDir = path.resolve(targetDir);
  if (!fs.existsSync(absDir)) {
    throw new Error(`Klasör bulunamadı: ${absDir}`);
  }

  const checks = [];
  const addCheck = (id, category, title, passed, detail) => {
    checks.push({ id, category, title, passed, detail });
  };

  const readIfExists = (rel) => {
    const p = path.join(absDir, rel);
    return fs.existsSync(p) ? fs.readFileSync(p, 'utf8') : null;
  };

  const pubspec = readIfExists('pubspec.yaml') || '';
  const gitignore = readIfExists('.gitignore') || '';
  const analysis = readIfExists('analysis_options.yaml') || '';
  const dartFiles = walkDartFiles(path.join(absDir, 'lib'));
  const dartContents = dartFiles.map((f) => ({
    file: path.relative(absDir, f),
    content: fs.readFileSync(f, 'utf8'),
  }));

  // 1. MASVS-STORAGE: flutter_secure_storage
  addCheck(
    'MASVS-STORAGE-1',
    'Storage',
    'Şifreli yerel depolama (flutter_secure_storage)',
    pubspec.includes('flutter_secure_storage'),
    pubspec.includes('flutter_secure_storage')
      ? 'pubspec.yaml içinde flutter_secure_storage tanımlı.'
      : 'flutter_secure_storage eksik; hassas veriler düz metin saklanma riskinde.'
  );

  // 2. MASVS-STORAGE: .env protection in .gitignore
  addCheck(
    'MASVS-STORAGE-2',
    'Storage',
    '.gitignore içinde .env / anahtar koruması',
    /^\.env$/m.test(gitignore),
    /^\.env$/m.test(gitignore)
      ? '.env dosyası git takibinden hariç tutulmuş.'
      : '.gitignore içinde .env kuralı bulunamadı.'
  );

  // 3. MASVS-STORAGE: Hardcoded secrets scan in lib/
  const secretRegex = /(api[_-]?key|secret|password|token)\s*[:=]\s*['"][A-Za-z0-9_\-]{12,}['"]/i;
  const secretHits = dartContents
    .filter((d) => secretRegex.test(d.content))
    .map((d) => d.file);
  addCheck(
    'MASVS-STORAGE-3',
    'Storage',
    'Kaynak kodda sabitlenmiş (hardcoded) gizli anahtar taraması',
    secretHits.length === 0,
    secretHits.length === 0
      ? 'lib/ altında sabitlenmiş gizli anahtar tespit edilmedi.'
      : `Şüpheli sabit anahtar bulundu: ${secretHits.join(', ')}`
  );

  // 4. MASVS-NETWORK: Cleartext HTTP scan
  const httpHits = dartContents
    .filter((d) => /['"]http:\/\/(?!localhost|127\.0\.0\.1)/i.test(d.content))
    .map((d) => d.file);
  addCheck(
    'MASVS-NETWORK-1',
    'Network',
    'Şifresiz HTTP (cleartext) bağlantı taraması',
    httpHits.length === 0,
    httpHits.length === 0
      ? 'Şifresiz http:// uç noktası tespit edilmedi.'
      : `Güvensiz http:// kullanımı bulundu: ${httpHits.join(', ')}`
  );

  // 5. MASVS-NETWORK: Disabled TLS certificate verification
  const badCertHits = dartContents
    .filter((d) => /badCertificateCallback\s*=\s*\([^)]*\)\s*=>\s*true/i.test(d.content))
    .map((d) => d.file);
  addCheck(
    'MASVS-NETWORK-2',
    'Network',
    'TLS sertifika doğrulama atlama (badCertificateCallback => true) kontrolü',
    badCertHits.length === 0,
    badCertHits.length === 0
      ? 'TLS doğrulama devre dışı bırakılmamış.'
      : `KRİTİK: Sertifika doğrulaması devre dışı bırakılmış: ${badCertHits.join(', ')}`
  );

  // 6. MASVS-CODE: Strict analysis_options.yaml
  addCheck(
    'MASVS-CODE-1',
    'Code Quality',
    'Sıkı statik analiz kuralları (analysis_options.yaml + avoid_print)',
    analysis.includes('avoid_print'),
    analysis.includes('avoid_print')
      ? 'analysis_options.yaml güvenlik/kalite kuralları aktif.'
      : 'analysis_options.yaml eksik veya avoid_print kuralı tanımlı değil.'
  );

  // 7. MASVS-PRIVACY: Direct print() usage in lib/
  const printHits = dartContents
    .filter((d) => /\bprint\s*\(/.test(d.content))
    .map((d) => d.file);
  addCheck(
    'MASVS-PRIVACY-1',
    'Privacy',
    'Üretimde veri sızdırabilecek print() kullanımı taraması',
    printHits.length === 0,
    printHits.length === 0
      ? 'Doğrudan print() çağrısı bulunmadı.'
      : `print() kullanımı tespit edildi: ${printHits.join(', ')}`
  );

  // 8. AI Guardrails presence
  const aiFiles = ['AGENTS.md', '.cursorrules', '.github/copilot-instructions.md', 'SECURITY_RULES.md'];
  const presentAiFiles = aiFiles.filter((f) => fs.existsSync(path.join(absDir, f)));
  addCheck(
    'AI-GUARD-1',
    'AI Guardrails',
    'Yapay zeka kod üretim güvenlik kural dosyaları',
    presentAiFiles.length > 0,
    presentAiFiles.length > 0
      ? `Bulunan AI kural dosyaları: ${presentAiFiles.join(', ')}`
      : 'Hiçbir AI güvenlik kural dosyası (AGENTS.md, .cursorrules vb.) bulunamadı.'
  );

  // 9. CI Security Pipeline
  const hasCi = fs.existsSync(path.join(absDir, '.github/workflows/security-ci.yml'));
  addCheck(
    'DEVSECOPS-1',
    'DevSecOps',
    'Otomatik CI güvenlik kapısı (security-ci.yml)',
    hasCi,
    hasCi
      ? 'GitHub Actions güvenlik CI hattı mevcut.'
      : 'Otomatik güvenlik CI iş akışı bulunamadı.'
  );

  const passedCount = checks.filter((c) => c.passed).length;
  const score = Math.round((passedCount / checks.length) * 100);

  return {
    targetDir: absDir,
    dartFileCount: dartFiles.length,
    passedCount,
    totalCount: checks.length,
    score,
    checks,
  };
}
