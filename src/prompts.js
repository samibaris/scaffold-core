import readline from 'node:readline/promises';
import { stdin as input, stdout as output } from 'node:process';
import {
  AI_ASSISTANTS,
  ARCHITECTURES,
  SCALES,
  SECURITY_LEVELS,
  STATE_MANAGERS,
  sanitizeOrgId,
  sanitizeProjectName,
} from './config.js';
import { c, section } from './ui.js';

async function askText(rl, label, defaultValue) {
  const answer = await rl.question(`${c.bold(label)} ${c.gray(`(${defaultValue})`)}: `);
  return answer.trim() || defaultValue;
}

async function askChoice(rl, title, optionsObj, defaultKey) {
  const keys = Object.keys(optionsObj);
  console.log(`\n${c.bold(title)}`);
  keys.forEach((key, idx) => {
    const item = optionsObj[key];
    const rec = key === defaultKey ? c.green(' [Önerilen]') : '';
    console.log(`  ${c.cyan(`${idx + 1})`)} ${c.bold(item.label)}${rec}`);
    if (item.description) {
      console.log(`     ${c.gray(item.description)}`);
    }
  });

  const defaultIndex = keys.indexOf(defaultKey) + 1;
  while (true) {
    const raw = (await rl.question(`Seçiminiz ${c.gray(`[1-${keys.length}, varsayılan: ${defaultIndex}]`)}: `)).trim();
    if (!raw) return defaultKey;
    const num = Number(raw);
    if (Number.isInteger(num) && num >= 1 && num <= keys.length) {
      return keys[num - 1];
    }
    if (keys.includes(raw)) {
      return raw;
    }
    console.log(c.yellow(`Lütfen 1 ile ${keys.length} arasında geçerli bir sayı girin.`));
  }
}

export async function runInteractiveWizard(initialDir) {
  const rl = readline.createInterface({ input, output });
  try {
    section('1/5 • Proje Bilgileri');
    const defaultName = initialDir ? sanitizeProjectName(initialDir) : 'my_secure_app';
    const projectName = sanitizeProjectName(await askText(rl, 'Proje adı (snake_case)', defaultName));
    const orgId = sanitizeOrgId(await askText(rl, 'Paket / Organizasyon kimliği', 'com.example'));

    section('2/5 • Proje Büyüklüğü (Ölçek)');
    const scale = await askChoice(rl, 'Uygulamanızın hedef ölçeği nedir?', SCALES, 'medium');
    const scalePreset = SCALES[scale];

    section('3/5 • Mimari ve State Management');
    const architecture = await askChoice(
      rl,
      'Mimari yaklaşımını seçin:',
      ARCHITECTURES,
      scalePreset.recommendedArch
    );
    const stateManager = await askChoice(
      rl,
      'State Management yöntemini seçin:',
      STATE_MANAGERS,
      scalePreset.recommendedState
    );

    section('4/5 • OWASP MASVS Güvenlik Seviyesi');
    const securityLevel = await askChoice(
      rl,
      'Hedef güvenlik seviyesini seçin:',
      SECURITY_LEVELS,
      'standard'
    );

    section('5/5 • Yapay Zeka Kod Asistanı (AI Guardrails)');
    const aiAssistant = await askChoice(
      rl,
      'Hangi yapay zeka kod asistanı için kural dosyaları üretilsin?',
      AI_ASSISTANTS,
      'all'
    );

    return {
      projectName,
      orgId,
      scale,
      architecture,
      stateManager,
      securityLevel,
      aiAssistant,
    };
  } finally {
    rl.close();
  }
}
