const String kVersion = '0.1.0';

class ScalePreset {
  const ScalePreset({
    required this.id,
    required this.label,
    required this.description,
    required this.recommendedArch,
    required this.recommendedState,
  });

  final String id;
  final String label;
  final String description;
  final String recommendedArch;
  final String recommendedState;
}

class OptionItem {
  const OptionItem({
    required this.id,
    required this.label,
    required this.description,
    this.pubspecDep = '',
    this.features = const <String>[],
  });

  final String id;
  final String label;
  final String description;
  final String pubspecDep;
  final List<String> features;
}

class ScaffoldOptions {
  const ScaffoldOptions({
    required this.projectName,
    required this.orgId,
    required this.scale,
    required this.architecture,
    required this.stateManager,
    required this.securityLevel,
    required this.aiAssistant,
    this.force = false,
  });

  final String projectName;
  final String orgId;
  final String scale;
  final String architecture;
  final String stateManager;
  final String securityLevel;
  final String aiAssistant;
  final bool force;
}

const Map<String, ScalePreset> kScales = {
  'small': ScalePreset(
    id: 'small',
    label: 'Küçük Ölçek (MVP / Prototip / 1-5 Ekran)',
    description: 'Hızlı başlangıç, düşük dosya karmaşıklığı, temel modülerlik.',
    recommendedArch: 'mvvm',
    recommendedState: 'provider',
  ),
  'medium': ScalePreset(
    id: 'medium',
    label: 'Orta Ölçek (Üretim Uygulaması / 5-20 Ekran)',
    description: 'Özellik odaklı (Feature-First) yapı, ölçeklenebilir bağımlılık ve durum yönetimi.',
    recommendedArch: 'feature_first',
    recommendedState: 'riverpod',
  ),
  'large': ScalePreset(
    id: 'large',
    label: 'Büyük / Kurumsal Ölçek (Çoklu Ekip / 20+ Ekran)',
    description: 'Katı katman ayrımı (Clean Architecture), yüksek test edilebilirlik ve öngörülebilir akış.',
    recommendedArch: 'clean',
    recommendedState: 'bloc',
  ),
};

const Map<String, OptionItem> kArchitectures = {
  'mvvm': OptionItem(
    id: 'mvvm',
    label: 'MVVM / Katmanlı Mimari (Layered)',
    description: 'Model - View - ViewModel ayrımı; küçük ve orta projeler için yalın yapı.',
  ),
  'feature_first': OptionItem(
    id: 'feature_first',
    label: 'Feature-First Katmanlı Mimari',
    description: 'Her özellik kendi data/presentation klasörünü barındırır; orta ölçekli projeler için ideal.',
  ),
  'clean': OptionItem(
    id: 'clean',
    label: 'Clean Architecture (Domain / Data / Presentation)',
    description: 'Bağımlılık tersine çevirme (DIP) ve katı katman sınırları; büyük/kurumsal projeler için.',
  ),
};

const Map<String, OptionItem> kStateManagers = {
  'provider': OptionItem(
    id: 'provider',
    label: 'Provider',
    pubspecDep: '  provider: ^6.1.2',
    description: 'Flutter ekibi tarafından önerilen hafif ve öğrenmesi kolay durum yönetimi.',
  ),
  'riverpod': OptionItem(
    id: 'riverpod',
    label: 'Riverpod',
    pubspecDep: '  flutter_riverpod: ^2.6.1',
    description: 'Derleme zamanı güvenli, test edilebilir ve modern reaktif durum yönetimi.',
  ),
  'bloc': OptionItem(
    id: 'bloc',
    label: 'BLoC (flutter_bloc)',
    pubspecDep: '  flutter_bloc: ^8.1.6\n  equatable: ^2.0.5',
    description: 'Event/State tabanlı, katı ve izlenebilir kurumsal durum yönetimi.',
  ),
};

const Map<String, OptionItem> kSecurityLevels = {
  'basic': OptionItem(
    id: 'basic',
    label: 'Temel (OWASP MASVS-L1 Başlangıç)',
    description: 'Şifreli depolama, --dart-define yapılandırması, güvenli loglama ve linter.',
    features: [
      'flutter_secure_storage ile şifreli yerel saklama',
      '--dart-define / .env tabanlı gizli anahtar yönetimi',
      'Güvenli loglama (release modda log bastırma)',
      'Sıkı analysis_options.yaml statik analiz kuralları',
    ],
  ),
  'standard': OptionItem(
    id: 'standard',
    label: 'Standart (OWASP MASVS-L1 Tam Uyum)',
    description: 'Temel korumalar + Dio güvenli HTTP istemcisi + CI güvenlik tarama hattı.',
    features: [
      'Temel seviyedeki tüm korumalar',
      'Dio güvenli HTTP istemcisi + Auth Token Interceptor',
      'HTTPS zorunluluğu ve zaman aşımı koruması',
      'GitHub Actions güvenlik CI hattı (analyze + secret tarama)',
    ],
  ),
  'high': OptionItem(
    id: 'high',
    label: 'Yüksek (OWASP MASVS-L2 / Finans & Kritik Veri)',
    description: 'Standart korumalar + SSL Pinning + IntegrityGuard + Obfuscation derleme betiği.',
    features: [
      'Standart seviyedeki tüm korumalar',
      'SSL / Certificate Pinning altyapısı (SHA-256 parmak izi doğrulama)',
      'Root / Jailbreak ve debug ortam tespit kancası (IntegrityGuard)',
      'Kod karartma (obfuscation) ve split-debug-info derleme betiği',
    ],
  ),
};

const Map<String, OptionItem> kAiAssistants = {
  'all': OptionItem(
    id: 'all',
    label: 'Tümü (AGENTS.md + Cursor + GitHub Copilot + SECURITY_RULES.md)',
    description: 'Tüm yaygın yapay zeka kod asistanları için güvenlik kural dosyaları üretir.',
  ),
  'cursor': OptionItem(
    id: 'cursor',
    label: 'Cursor (.cursorrules + SECURITY_RULES.md)',
    description: 'Cursor IDE için güvenlik ve mimari kural seti.',
  ),
  'copilot': OptionItem(
    id: 'copilot',
    label: 'GitHub Copilot (.github/copilot-instructions.md + SECURITY_RULES.md)',
    description: 'GitHub Copilot için depo talimatları.',
  ),
  'claude': OptionItem(
    id: 'claude',
    label: 'Claude / Antigravity / Genel Ajanlar (AGENTS.md + SECURITY_RULES.md)',
    description: 'Genel ajan standartı olan AGENTS.md kural dosyası.',
  ),
};

String sanitizeProjectName(String? raw) {
  final cleaned = (raw ?? 'my_secure_app')
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9_]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  return cleaned.isEmpty ? 'my_secure_app' : cleaned;
}

String sanitizeOrgId(String? raw) {
  final cleaned = (raw ?? 'com.example')
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9.]+'), '')
      .replaceAll(RegExp(r'^\.+|\.+$'), '');
  return cleaned.isEmpty ? 'com.example' : cleaned;
}
