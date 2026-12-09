# ScaffoldCore (`sc`)

> **Yapay Zeka ile Geliştirilen Flutter Tabanlı Mobil Uygulamalar İçin Base Repo ve Güvenlik Çerçevesi**  
> *A Base Repository and Security Framework for AI-Assisted Flutter-Based Mobile Applications*

`ScaffoldCore` (`sc`), geliştiricilerin proje büyüklüğüne göre uygun **Flutter mimarisini**, **state management** yaklaşımını, **OWASP MASVS** uyumlu güvenlik katmanlarını ve **yapay zeka kod asistanı güvenlik kurallarını (AI Guardrails)** etkileşimli bir terminal sihirbazıyla saniyeler içinde kurmasını sağlayan, **%100 Dart** ile yazılmış sıfır-bağımlılıklı CLI aracıdır.

---

## Özellikler

- **Ölçeğe Göre Etkileşimli Kurulum (`sc init`):** Proje ölçeğine (Küçük / Orta / Büyük) göre uygun mimari ve state management önerisi sunar.
- **3 Mimari + 3 State Management Kombinasyonu:**
  - **Küçük Ölçek:** MVVM (Katmanlı) + `Provider`
  - **Orta Ölçek:** Feature-First + `Riverpod`
  - **Büyük / Kurumsal Ölçek:** Clean Architecture + `BLoC`
- **OWASP MASVS Uyumlu Güvenlik Katmanı (Temel / Standart / Yüksek):**
  - `flutter_secure_storage` şifreli yerel depolama sarmalayıcısı
  - `--dart-define` / `.env` tabanlı gizli anahtar yönetimi (`EnvConfig`)
  - Release modda log bastıran ve hassas alanları maskeleyen `AppLogger`
  - HTTPS zorunlu `SecureHttpClient` (Dio + Auth Interceptor + opsiyonel SSL Certificate Pinning)
  - Yüksek güvenlikte `IntegrityGuard` ve obfuscated release derleme betiği (`scripts/build_release.sh`)
- **Yapay Zeka Proje Bağlamı, Güvenlik Kuralları ve Çapraz Araç Skill Seti:**
  - Kurulum seçimlerini, klasör ağacını, kurulu servisleri ve aktif güvenlik katmanlarını tek sayfada özetleyen otomatik **`PROJECT_CONTEXT.md`** (yapay zeka araçlarına projeyi her oturumda yeniden anlatma ihtiyacını ortadan kaldırır).
  - Seçilen mimari ve güvenlik seviyesine göre otomatik `AGENTS.md`, `.cursorrules`, `.github/copilot-instructions.md` ve `SECURITY_RULES.md` üretimi.
  - Tüm yapay zeka araçlarının ortak okuyabileceği `.agents/skills/<skill>/SKILL.md` standardında, seçilen mimari/state management/güvenlik seviyesine göre özelleşen 6 dinamik skill: `add-feature`, `security-review`, `project-maintenance`, `api-and-networking`, `testing-and-verification`, `release-hardening`.
- **Statik Güvenlik Denetimi (`sc audit`):**
  - Herhangi bir Flutter projesini 11 temel OWASP ve AI kural/skill/bağlam uyumluluğu kriteri üzerinden tarayıp **0–100 uyum skoru** raporlar.

---

## Kurulum

Gereksinim: **Dart SDK >= 3.0** (Flutter kurulu sistemlerde hazır gelir)

### 1. Doğrudan GitHub Üzerinden Tek Komutla Kurulum (3. Şahıslar İçin)
```bash
dart pub global activate --source git https://github.com/samibaris/scaffold-core.git
```

### 2. Yerel Geliştirme İçin Kurulum
```bash
git clone https://github.com/samibaris/scaffold-core.git
cd scaffold-core
dart pub global activate --source path .
```

Kurulumdan sonra terminalde doğrudan `sc` komutunu kullanabilirsiniz (`~/.pub-cache/bin` PATH'te olmalıdır):

```bash
sc --help
```

*(Global aktivasyon yapmadan çalıştırmak için: `dart run bin/sc.dart --help`)*

---

## Kullanım

### 1. Etkileşimli Base Repo Oluşturma
```bash
sc init
```

### 2. Parametreli (Hızlı) Kurulum
```bash
sc init my_fintech_app --scale large --arch clean --state bloc --security high --ai all
```

### 3. Flutter Projesini Güvenlik Açısından Denetleme
```bash
sc audit ./my_fintech_app
```

### 4. Desteklenen Mimari ve Güvenlik Matrisini Görüntüleme
```bash
sc info
```

---

## Analiz ve Testler

```bash
dart analyze
dart run test/cli_test.dart
```

---

## Akademik Bağlam

Bu çalışma, **Ahmet Yesevi Üniversitesi Mühendislik Fakültesi – Yazılım Mühendisliği Yüksek Lisans Programı** kapsamında dönem projesi olarak geliştirilmektedir.

- **Hazırlayan:** Sami Barış Şengezer
- **Danışman:** Dr. Öğr. Üyesi Kazım KILIÇ
- **Lisans:** MIT
