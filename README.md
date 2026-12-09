# ScaffoldCore (`sc`)

> **Yapay Zeka ile Geliştirilen Flutter Tabanlı Mobil Uygulamalar İçin Base Repo ve Güvenlik Çerçevesi**  
> *A Base Repository and Security Framework for AI-Assisted Flutter-Based Mobile Applications*

`ScaffoldCore` (`sc`), geliştiricilerin proje büyüklüğüne göre uygun **Flutter mimarisini**, **state management** yaklaşımını, **OWASP MASVS** uyumlu güvenlik katmanlarını ve **yapay zeka kod asistanı güvenlik kurallarını (AI Guardrails)** etkileşimli bir terminal sihirbazıyla saniyeler içinde kurmasını sağlayan sıfır-bağımlılıklı CLI aracıdır.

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
- **Yapay Zeka Güvenlik Kuralları (AI Guardrails):**
  - Seçilen mimari ve güvenlik seviyesine göre otomatik `AGENTS.md`, `.cursorrules`, `.github/copilot-instructions.md` ve `SECURITY_RULES.md` üretimi.
- **Statik Güvenlik Denetimi (`sc audit`):**
  - Herhangi bir Flutter projesini OWASP MASVS ve AI kural uyumluluğu açısından tarayıp **0–100 uyum skoru** raporlar.

---

## Kurulum

Gereksinim: **Node.js >= 18**

```bash
git clone <repo-url>
cd scaffold-core
npm link
```

Kurulumdan sonra terminalde doğrudan `sc` komutunu kullanabilirsiniz:

```bash
sc --help
```

*(Global link yapmadan çalıştırmak için: `node ./bin/sc.js --help`)*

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

## Testleri Çalıştırma

```bash
npm test
```

---

## Akademik Bağlam

Bu çalışma, **Ahmet Yesevi Üniversitesi Mühendislik Fakültesi – Yazılım Mühendisliği Yüksek Lisans Programı** kapsamında dönem projesi olarak geliştirilmektedir.

- **Hazırlayan:** Sami Barış Şengezer
- **Danışman:** Dr. Öğr. Üyesi Kazım KILIÇ
- **Lisans:** MIT
