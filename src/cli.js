import path from 'node:path';
import {
  AI_ASSISTANTS,
  ARCHITECTURES,
  SCALES,
  SECURITY_LEVELS,
  STATE_MANAGERS,
  VERSION,
  sanitizeOrgId,
  sanitizeProjectName,
} from './config.js';
import { runInteractiveWizard } from './prompts.js';
import { generateProject } from './generator.js';
import { auditProject } from './auditor.js';
import { c, error, info, printBanner, section, success, warn } from './ui.js';

function parseArgs(argv) {
  const positional = [];
  const flags = {};

  for (let i = 0; i < argv.length; i++) {
    const arg = argv[i];
    if (arg.startsWith('--')) {
      const [key, inlineVal] = arg.slice(2).split('=');
      if (inlineVal !== undefined) {
        flags[key] = inlineVal;
      } else if (argv[i + 1] && !argv[i + 1].startsWith('-')) {
        flags[key] = argv[++i];
      } else {
        flags[key] = true;
      }
    } else if (arg.startsWith('-')) {
      flags[arg.slice(1)] = true;
    } else {
      positional.push(arg);
    }
  }
  return { positional, flags };
}

function printHelp() {
  printBanner(VERSION);
  console.log(`${c.bold('Kullanım:')}`);
  console.log(`  sc <komut> [seçenekler]\n`);
  console.log(`${c.bold('Komutlar:')}`);
  console.log(`  ${c.cyan('sc init [klasör]')}     Etkileşimli sihirbaz ile güvenli Flutter base repo oluşturur`);
  console.log(`  ${c.cyan('sc create [klasör]')}   'sc init' ile aynıdır`);
  console.log(`  ${c.cyan('sc audit [klasör]')}    Bir Flutter projesini OWASP MASVS & AI kurallarına göre denetler`);
  console.log(`  ${c.cyan('sc info')}              Ölçek, mimari, state management ve güvenlik matrisini listeler\n`);
  console.log(`${c.bold('Etkileşimsiz (Non-Interactive) Seçenekler (sc init):')}`);
  console.log(`  --name <ad>          Proje adı (snake_case)`);
  console.log(`  --org <paket>        Organizasyon kimliği (varsayılan: com.example)`);
  console.log(`  --scale <ölçek>      small | medium | large`);
  console.log(`  --arch <mimari>      mvvm | feature_first | clean`);
  console.log(`  --state <durum>      provider | riverpod | bloc`);
  console.log(`  --security <seviye>  basic | standard | high`);
  console.log(`  --ai <asistan>       all | cursor | copilot | claude`);
  console.log(`  --yes, -y            Varsayılanlarla sorusuz oluştur`);
  console.log(`  --force              Dolu hedef klasörün üzerine yaz`);
  console.log(`  --version, -v        Sürüm bilgisini göster`);
  console.log(`  --help, -h           Bu yardım ekranını göster\n`);
}

function printInfo() {
  printBanner(VERSION);
  section('Proje Ölçeği → Önerilen Mimari & State Management');
  for (const scale of Object.values(SCALES)) {
    console.log(
      `  • ${c.bold(scale.id.padEnd(7))} → ${scale.label}\n    ${c.gray(
        `Önerilen: ${ARCHITECTURES[scale.recommendedArch].label} + ${STATE_MANAGERS[scale.recommendedState].label}`
      )}`
    );
  }

  section('OWASP MASVS Güvenlik Seviyeleri');
  for (const lvl of Object.values(SECURITY_LEVELS)) {
    console.log(`  • ${c.bold(lvl.id.padEnd(9))} → ${lvl.label}`);
    lvl.features.forEach((f) => console.log(`      ${c.gray(`- ${f}`)}`));
  }

  section('Desteklenen AI Guardrail Profilleri');
  for (const ai of Object.values(AI_ASSISTANTS)) {
    console.log(`  • ${c.bold(ai.id.padEnd(8))} → ${ai.label}`);
  }
  console.log('');
}

function validateOption(name, value, allowedObj) {
  if (!allowedObj[value]) {
    throw new Error(
      `Geçersiz --${name} değeri: '${value}'. Geçerli değerler: ${Object.keys(allowedObj).join(', ')}`
    );
  }
}

async function handleInit(positional, flags) {
  printBanner(VERSION);

  const nonInteractive = Boolean(
    flags.yes || flags.y || flags.scale || flags.arch || flags.state || flags.security
  );

  let opts;
  if (nonInteractive) {
    const scale = flags.scale || 'medium';
    validateOption('scale', scale, SCALES);
    const preset = SCALES[scale];

    const architecture = flags.arch || preset.recommendedArch;
    validateOption('arch', architecture, ARCHITECTURES);

    const stateManager = flags.state || preset.recommendedState;
    validateOption('state', stateManager, STATE_MANAGERS);

    const securityLevel = flags.security || 'standard';
    validateOption('security', securityLevel, SECURITY_LEVELS);

    const aiAssistant = flags.ai || 'all';
    validateOption('ai', aiAssistant, AI_ASSISTANTS);

    const projectName = sanitizeProjectName(flags.name || positional[1] || 'my_secure_app');
    const orgId = sanitizeOrgId(flags.org || 'com.example');

    opts = {
      projectName,
      orgId,
      scale,
      architecture,
      stateManager,
      securityLevel,
      aiAssistant,
      force: Boolean(flags.force),
    };
  } else {
    opts = await runInteractiveWizard(positional[1]);
    opts.force = Boolean(flags.force);
  }

  const targetDir = positional[1] || opts.projectName;
  const result = generateProject(targetDir, opts);

  section('Base Repo Başarıyla Oluşturuldu');
  success(`Hedef klasör: ${c.bold(result.targetDir)}`);
  info(`Mimari: ${ARCHITECTURES[opts.architecture].label}`);
  info(`State Management: ${STATE_MANAGERS[opts.stateManager].label}`);
  info(`Güvenlik Seviyesi: ${SECURITY_LEVELS[opts.securityLevel].label}`);
  info(`Üretilen dosya sayısı: ${result.files.length}`);

  console.log(`\n${c.bold('Sonraki Adımlar:')}`);
  console.log(`  cd ${path.relative(process.cwd(), result.targetDir) || '.'}`);
  console.log(`  sc audit .`);
  console.log(`  flutter pub get && flutter analyze\n`);
}

function handleAudit(positional) {
  printBanner(VERSION);
  const targetDir = positional[1] || '.';
  const report = auditProject(targetDir);

  section(`Güvenlik & AI Guardrail Denetim Raporu (${report.targetDir})`);
  console.log(c.gray(`Taranan Dart dosyası: ${report.dartFileCount}\n`));

  for (const item of report.checks) {
    const badge = item.passed ? c.green('PASS') : c.red('FAIL');
    console.log(`  [${badge}] ${c.bold(item.id)} (${item.category}) — ${item.title}`);
    console.log(`         ${c.gray(item.detail)}`);
  }

  const scoreColor = report.score >= 80 ? c.green : report.score >= 50 ? c.yellow : c.red;
  console.log(
    `\n${c.bold('Uyum Skoru:')} ${scoreColor(c.bold(`${report.score}/100`))} (${report.passedCount}/${report.totalCount} kontrol geçti)\n`
  );

  if (report.score < 100) {
    warn('Eksik güvenlik kontrolleri tespit edildi. Ayrıntılar için yukarıdaki FAIL maddelerini inceleyin.');
  } else {
    success('Proje tüm ScaffoldCore OWASP MASVS & AI Guardrail temel kontrollerinden geçti!');
  }
}

export async function runCli(argv) {
  const { positional, flags } = parseArgs(argv);
  const cmd = positional[0];

  if (flags.version || flags.v) {
    console.log(`ScaffoldCore (sc) v${VERSION}`);
    return;
  }

  if (!cmd || flags.help || flags.h || cmd === 'help') {
    printHelp();
    return;
  }

  try {
    if (cmd === 'init' || cmd === 'create') {
      await handleInit(positional, flags);
    } else if (cmd === 'audit') {
      handleAudit(positional);
    } else if (cmd === 'info') {
      printInfo();
    } else {
      error(`Bilinmeyen komut: '${cmd}'`);
      console.log(`Yardım için '${c.cyan('sc --help')}' çalıştırın.`);
      process.exitCode = 1;
    }
  } catch (err) {
    error(err.message);
    process.exitCode = 1;
  }
}
