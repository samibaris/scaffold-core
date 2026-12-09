import 'dart:io';
import 'config.dart';
import 'ui.dart';

String _askText(String label, String defaultValue) {
  stdout.write('${Ansi.bold(label)} ${Ansi.gray('($defaultValue)')}: ');
  final input = stdin.readLineSync()?.trim();
  if (input == null || input.isEmpty) {
    return defaultValue;
  }
  return input;
}

String _askChoice(
  String title,
  Map<String, ({String label, String description})> options,
  String defaultKey,
) {
  final keys = options.keys.toList();
  stdout.writeln('\n${Ansi.bold(title)}');
  for (var i = 0; i < keys.length; i++) {
    final key = keys[i];
    final item = options[key]!;
    final rec = key == defaultKey ? Ansi.green(' [Önerilen]') : '';
    stdout.writeln('  ${Ansi.cyan('${i + 1})')} ${Ansi.bold(item.label)}$rec');
    if (item.description.isNotEmpty) {
      stdout.writeln('     ${Ansi.gray(item.description)}');
    }
  }

  final defaultIndex = keys.indexOf(defaultKey) + 1;
  while (true) {
    stdout.write(
      'Seçiminiz ${Ansi.gray('[1-${keys.length}, varsayılan: $defaultIndex]')}: ',
    );
    final raw = stdin.readLineSync()?.trim();
    if (raw == null || raw.isEmpty) {
      return defaultKey;
    }
    final num = int.tryParse(raw);
    if (num != null && num >= 1 && num <= keys.length) {
      return keys[num - 1];
    }
    if (keys.contains(raw)) {
      return raw;
    }
    stdout.writeln(
      Ansi.yellow('Lütfen 1 ile ${keys.length} arasında geçerli bir sayı girin.'),
    );
  }
}

ScaffoldOptions runInteractiveWizard(String? initialDir) {
  Ui.section('1/5 • Proje Bilgileri');
  final defaultName =
      initialDir != null ? sanitizeProjectName(initialDir) : 'my_secure_app';
  final projectName = sanitizeProjectName(
    _askText('Proje adı (snake_case)', defaultName),
  );
  final orgId = sanitizeOrgId(
    _askText('Paket / Organizasyon kimliği', 'com.example'),
  );

  Ui.section('2/5 • Proje Büyüklüğü (Ölçek)');
  final scale = _askChoice(
    'Uygulamanızın hedef ölçeği nedir?',
    {
      for (final e in kScales.entries)
        e.key: (label: e.value.label, description: e.value.description),
    },
    'medium',
  );
  final scalePreset = kScales[scale]!;

  Ui.section('3/5 • Mimari ve State Management');
  final architecture = _askChoice(
    'Mimari yaklaşımını seçin:',
    {
      for (final e in kArchitectures.entries)
        e.key: (label: e.value.label, description: e.value.description),
    },
    scalePreset.recommendedArch,
  );
  final stateManager = _askChoice(
    'State Management yöntemini seçin:',
    {
      for (final e in kStateManagers.entries)
        e.key: (label: e.value.label, description: e.value.description),
    },
    scalePreset.recommendedState,
  );

  Ui.section('4/5 • OWASP MASVS Güvenlik Seviyesi');
  final securityLevel = _askChoice(
    'Hedef güvenlik seviyesini seçin:',
    {
      for (final e in kSecurityLevels.entries)
        e.key: (label: e.value.label, description: e.value.description),
    },
    'standard',
  );

  Ui.section('5/5 • Yapay Zeka Kod Asistanı (AI Guardrails)');
  final aiAssistant = _askChoice(
    'Hangi yapay zeka kod asistanı için kural dosyaları üretilsin?',
    {
      for (final e in kAiAssistants.entries)
        e.key: (label: e.value.label, description: e.value.description),
    },
    'all',
  );

  return ScaffoldOptions(
    projectName: projectName,
    orgId: orgId,
    scale: scale,
    architecture: architecture,
    stateManager: stateManager,
    securityLevel: securityLevel,
    aiAssistant: aiAssistant,
  );
}
