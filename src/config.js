export const VERSION = '0.1.0';

export const SCALES = {
  small: {
    id: 'small',
    label: 'Küçük Ölçek (MVP / Prototip / 1-5 Ekran)',
    description: 'Hızlı başlangıç, düşük dosya karmaşıklığı, temel modülerlik.',
    recommendedArch: 'mvvm',
    recommendedState: 'provider',
  },
  medium: {
    id: 'medium',
    label: 'Orta Ölçek (Üretim Uygulaması / 5-20 Ekran)',
    description: 'Özellik odaklı (Feature-First) yapı, ölçeklenebilir bağımlılık ve durum yönetimi.',
    recommendedArch: 'feature_first',
    recommendedState: 'riverpod',
  },
  large: {
    id: 'large',
    label: 'Büyük / Kurumsal Ölçek (Çoklu Ekip / 20+ Ekran)',
    description: 'Katı katman ayrımı (Clean Architecture), yüksek test edilebilirlik ve öngörülebilir akış.',
    recommendedArch: 'clean',
    recommendedState: 'bloc',
  },
};

export const ARCHITECTURES = {
  mvvm: {
    id: 'mvvm',
    label: 'MVVM / Katmanlı Mimari (Layered)',
    description: 'Model - View - ViewModel ayrımı; küçük ve orta projeler için yalın yapı.',
  },
  feature_first: {
    id: 'feature_first',
    label: 'Feature-First Katmanlı Mimari',
    description: 'Her özellik kendi data/presentation klasörünü barındırır; orta ölçekli projeler için ideal.',
  },
  clean: {
    id: 'clean',
    label: 'Clean Architecture (Domain / Data / Presentation)',
    description: 'Bağımlılık tersine çevirme (DIP) ve katı katman sınırları; büyük/kurumsal projeler için.',
  },
};

export const STATE_MANAGERS = {
  provider: {
    id: 'provider',
    label: 'Provider',
    pubspecDep: '  provider: ^6.1.2',
    description: 'Flutter ekibi tarafından önerilen hafif ve öğrenmesi kolay durum yönetimi.',
  },
  riverpod: {
    id: 'riverpod',
    label: 'Riverpod',
    pubspecDep: '  flutter_riverpod: ^2.6.1',
    description: 'Derleme zamanı güvenli, test edilebilir ve modern reaktif durum yönetimi.',
  },
  bloc: {
    id: 'bloc',
    label: 'BLoC (flutter_bloc)',
    pubspecDep: '  flutter_bloc: ^8.1.6\n  equatable: ^2.0.5',
    description: 'Event/State tabanlı, katı ve izlenebilir kurumsal durum yönetimi.',
  },
};

export const SECURITY_LEVELS = {
  basic: {
    id: 'basic',
    label: 'Temel (OWASP MASVS-L1 Başlangıç)',
    features: [
      'flutter_secure_storage ile şifreli yerel saklama',
      '--dart-define / .env tabanlı gizli anahtar yönetimi',
      'Güvenli loglama (release modda log bastırma)',
      'Sıkı analysis_options.yaml statik analiz kuralları',
    ],
  },
  standard: {
    id: 'standard',
    label: 'Standart (OWASP MASVS-L1 Tam Uyum)',
    features: [
      'Temel seviyedeki tüm korumalar',
      'Dio güvenli HTTP istemcisi + Auth Token Interceptor',
      'HTTPS zorunluluğu ve zaman aşımı koruması',
      'GitHub Actions güvenlik CI hattı (analyze + secret tarama)',
    ],
  },
  high: {
    id: 'high',
    label: 'Yüksek (OWASP MASVS-L2 / Finans & Kritik Veri)',
    features: [
      'Standart seviyedeki tüm korumalar',
      'SSL / Certificate Pinning altyapısı (SHA-256 parmak izi doğrulama)',
      'Root / Jailbreak ve debug ortam tespit kancası (IntegrityGuard)',
      'Kod karartma (obfuscation) ve split-debug-info derleme betiği',
    ],
  },
};

export const AI_ASSISTANTS = {
  all: {
    id: 'all',
    label: 'Tümü (AGENTS.md + Cursor + GitHub Copilot + SECURITY_RULES.md)',
    files: ['AGENTS.md', '.cursorrules', '.github/copilot-instructions.md', 'SECURITY_RULES.md'],
  },
  cursor: {
    id: 'cursor',
    label: 'Cursor (.cursorrules + SECURITY_RULES.md)',
    files: ['.cursorrules', 'SECURITY_RULES.md'],
  },
  copilot: {
    id: 'copilot',
    label: 'GitHub Copilot (.github/copilot-instructions.md + SECURITY_RULES.md)',
    files: ['.github/copilot-instructions.md', 'SECURITY_RULES.md'],
  },
  claude: {
    id: 'claude',
    label: 'Claude / Antigravity / Genel Ajanlar (AGENTS.md + SECURITY_RULES.md)',
    files: ['AGENTS.md', 'SECURITY_RULES.md'],
  },
};

export function sanitizeProjectName(raw) {
  return String(raw || 'my_secure_app')
    .trim()
    .toLowerCase()
    .replace(/[^a-z0-9_]+/g, '_')
    .replace(/^_+|_+$/g, '') || 'my_secure_app';
}

export function sanitizeOrgId(raw) {
  const cleaned = String(raw || 'com.example')
    .trim()
    .toLowerCase()
    .replace(/[^a-z0-9.]+/g, '')
    .replace(/^\.+|\.+$/g, '');
  return cleaned || 'com.example';
}
