import 'dart:io';
import 'auditor.dart';
import 'config.dart';
import 'generator.dart';
import 'prompts.dart';
import 'ui.dart';

class _ParsedArgs {
  const _ParsedArgs(this.positional, this.flags);

  final List<String> positional;
  final Map<String, Object> flags;

  String? stringFlag(String name) {
    final v = flags[name];
    return v is String ? v : null;
  }

  bool boolFlag(String name) => flags[name] == true;
}

_ParsedArgs _parseArgs(List<String> argv) {
  final positional = <String>[];
  final flags = <String, Object>{};

  for (var i = 0; i < argv.length; i++) {
    final arg = argv[i];
    if (arg.startsWith('--')) {
      final raw = arg.substring(2);
      final eqIndex = raw.indexOf('=');
      if (eqIndex != -1) {
        flags[raw.substring(0, eqIndex)] = raw.substring(eqIndex + 1);
      } else if (i + 1 < argv.length && !argv[i + 1].startsWith('-')) {
        flags[raw] = argv[++i];
      } else {
        flags[raw] = true;
      }
    } else if (arg.startsWith('-') && arg.length > 1) {
      flags[arg.substring(1)] = true;
    } else {
      positional.add(arg);
    }
  }
  return _ParsedArgs(positional, flags);
}

void _printHelp() {
  Ui.printBanner(kVersion);
  stdout.writeln(Ansi.bold('Kullanım:'));
  stdout.writeln('  sc <komut> [seçenekler]\n');
  stdout.writeln(Ansi.bold('Komutlar:'));
  stdout.writeln(
    '  ${Ansi.cyan('sc init [klasör]')}     Etkileşimli sihirbaz ile güvenli Flutter base repo oluşturur',
  );
  stdout.writeln(
    '  ${Ansi.cyan('sc create [klasör]')}   \'sc init\' ile aynıdır',
  );
  stdout.writeln(
    '  ${Ansi.cyan('sc audit [klasör]')}    Bir Flutter projesini OWASP MASVS & AI kurallarına göre denetler',
  );
  stdout.writeln(
    '  ${Ansi.cyan('sc info')}              Ölçek, mimari, state management ve güvenlik matrisini listeler\n',
  );
  stdout.writeln(Ansi.bold('Etkileşimsiz (Non-Interactive) Seçenekler (sc init):'));
  stdout.writeln('  --name <ad>          Proje adı (snake_case)');
  stdout.writeln('  --org <paket>        Organizasyon kimliği (varsayılan: com.example)');
  stdout.writeln('  --scale <ölçek>      small | medium | large');
  stdout.writeln('  --arch <mimari>      mvvm | feature_first | clean');
  stdout.writeln('  --state <durum>      provider | riverpod | bloc');
  stdout.writeln('  --security <seviye>  basic | standard | high');
  stdout.writeln('  --ai <asistan>       all | cursor | copilot | claude');
  stdout.writeln('  --yes, -y            Varsayılanlarla sorusuz oluştur');
  stdout.writeln('  --force              Dolu hedef klasörün üzerine yaz');
  stdout.writeln('  --version, -v        Sürüm bilgisini göster');
  stdout.writeln('  --help, -h           Bu yardım ekranını göster\n');
}

void _printInfo() {
  Ui.printBanner(kVersion);
  Ui.section('Proje Ölçeği → Önerilen Mimari & State Management');
  for (final scale in kScales.values) {
    final arch = kArchitectures[scale.recommendedArch]!.label;
    final state = kStateManagers[scale.recommendedState]!.label;
    stdout.writeln('  • ${Ansi.bold(scale.id.padRight(7))} → ${scale.label}');
    stdout.writeln('    ${Ansi.gray('Önerilen: $arch + $state')}');
  }

  Ui.section('OWASP MASVS Güvenlik Seviyeleri');
  for (final lvl in kSecurityLevels.values) {
    stdout.writeln('  • ${Ansi.bold(lvl.id.padRight(9))} → ${lvl.label}');
    for (final feature in lvl.features) {
      stdout.writeln('      ${Ansi.gray('- $feature')}');
    }
  }

  Ui.section('Desteklenen AI Guardrail Profilleri');
  for (final ai in kAiAssistants.values) {
    stdout.writeln('  • ${Ansi.bold(ai.id.padRight(8))} → ${ai.label}');
  }
  stdout.writeln('');
}

void _validateOption(String name, String value, Map<String, Object> allowed) {
  if (!allowed.containsKey(value)) {
    throw ArgumentError(
      'Geçersiz --$name değeri: \'$value\'. Geçerli değerler: ${allowed.keys.join(', ')}',
    );
  }
}

void _handleInit(_ParsedArgs args) {
  Ui.printBanner(kVersion);

  final nonInteractive = args.boolFlag('yes') ||
      args.boolFlag('y') ||
      args.flags.containsKey('scale') ||
      args.flags.containsKey('arch') ||
      args.flags.containsKey('state') ||
      args.flags.containsKey('security');

  final dirArg = args.positional.length > 1 ? args.positional[1] : null;
  final force = args.boolFlag('force');

  late final ScaffoldOptions opts;
  if (nonInteractive) {
    final scale = args.stringFlag('scale') ?? 'medium';
    _validateOption('scale', scale, kScales);
    final preset = kScales[scale]!;

    final architecture = args.stringFlag('arch') ?? preset.recommendedArch;
    _validateOption('arch', architecture, kArchitectures);

    final stateManager = args.stringFlag('state') ?? preset.recommendedState;
    _validateOption('state', stateManager, kStateManagers);

    final securityLevel = args.stringFlag('security') ?? 'standard';
    _validateOption('security', securityLevel, kSecurityLevels);

    final aiAssistant = args.stringFlag('ai') ?? 'all';
    _validateOption('ai', aiAssistant, kAiAssistants);

    final projectName = sanitizeProjectName(
      args.stringFlag('name') ?? dirArg ?? 'my_secure_app',
    );
    final orgId = sanitizeOrgId(args.stringFlag('org') ?? 'com.example');

    opts = ScaffoldOptions(
      projectName: projectName,
      orgId: orgId,
      scale: scale,
      architecture: architecture,
      stateManager: stateManager,
      securityLevel: securityLevel,
      aiAssistant: aiAssistant,
      force: force,
    );
  } else {
    final wizardOpts = runInteractiveWizard(dirArg);
    opts = ScaffoldOptions(
      projectName: wizardOpts.projectName,
      orgId: wizardOpts.orgId,
      scale: wizardOpts.scale,
      architecture: wizardOpts.architecture,
      stateManager: wizardOpts.stateManager,
      securityLevel: wizardOpts.securityLevel,
      aiAssistant: wizardOpts.aiAssistant,
      force: force,
    );
  }

  final targetDir = dirArg ?? opts.projectName;
  final result = generateProject(targetDir, opts);

  Ui.section('Base Repo Başarıyla Oluşturuldu');
  Ui.success('Hedef klasör: ${Ansi.bold(result.targetDir)}');
  Ui.info('Mimari: ${kArchitectures[opts.architecture]!.label}');
  Ui.info('State Management: ${kStateManagers[opts.stateManager]!.label}');
  Ui.info('Güvenlik Seviyesi: ${kSecurityLevels[opts.securityLevel]!.label}');
  Ui.info('Üretilen dosya sayısı: ${result.files.length}');

  stdout.writeln('\n${Ansi.bold('Sonraki Adımlar:')}');
  stdout.writeln('  cd $targetDir');
  stdout.writeln('  sc audit .');
  stdout.writeln('  flutter pub get && flutter analyze\n');
}

void _handleAudit(_ParsedArgs args) {
  Ui.printBanner(kVersion);
  final targetDir = args.positional.length > 1 ? args.positional[1] : '.';
  final report = auditProject(targetDir);

  Ui.section('Güvenlik & AI Guardrail Denetim Raporu (${report.targetDir})');
  stdout.writeln(Ansi.gray('Taranan Dart dosyası: ${report.dartFileCount}\n'));

  for (final item in report.checks) {
    final badge = item.passed ? Ansi.green('PASS') : Ansi.red('FAIL');
    stdout.writeln(
      '  [$badge] ${Ansi.bold(item.id)} (${item.category}) — ${item.title}',
    );
    stdout.writeln('         ${Ansi.gray(item.detail)}');
  }

  final scoreText = '${report.score}/100';
  final coloredScore = report.score >= 80
      ? Ansi.green(Ansi.bold(scoreText))
      : report.score >= 50
          ? Ansi.yellow(Ansi.bold(scoreText))
          : Ansi.red(Ansi.bold(scoreText));

  stdout.writeln(
    '\n${Ansi.bold('Uyum Skoru:')} $coloredScore (${report.passedCount}/${report.totalCount} kontrol geçti)\n',
  );

  if (report.score < 100) {
    Ui.warn(
      'Eksik güvenlik kontrolleri tespit edildi. Ayrıntılar için yukarıdaki FAIL maddelerini inceleyin.',
    );
  } else {
    Ui.success(
      'Proje tüm ScaffoldCore OWASP MASVS & AI Guardrail temel kontrollerinden geçti!',
    );
  }
}

int runCli(List<String> argv) {
  final args = _parseArgs(argv);
  final cmd = args.positional.isNotEmpty ? args.positional.first : null;

  if (args.boolFlag('version') || args.boolFlag('v')) {
    stdout.writeln('ScaffoldCore (sc) v$kVersion');
    return 0;
  }

  if (cmd == null || args.boolFlag('help') || args.boolFlag('h') || cmd == 'help') {
    _printHelp();
    return 0;
  }

  try {
    switch (cmd) {
      case 'init':
      case 'create':
        _handleInit(args);
        return 0;
      case 'audit':
        _handleAudit(args);
        return 0;
      case 'info':
        _printInfo();
        return 0;
      default:
        Ui.error('Bilinmeyen komut: \'$cmd\'');
        stdout.writeln('Yardım için \'${Ansi.cyan('sc --help')}\' çalıştırın.');
        return 1;
    }
  } catch (err) {
    Ui.error(err.toString());
    return 1;
  }
}
