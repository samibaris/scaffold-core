import fs from 'node:fs';
import path from 'node:path';
import { buildFlutterCoreTemplates } from './templates/flutterCore.js';
import { buildSecurityTemplates } from './templates/security.js';
import { buildArchitectureTemplates } from './templates/architectures.js';
import { buildAiGuardrailTemplates } from './templates/aiGuardrails.js';
import { buildCiTemplates } from './templates/ciPipeline.js';

export function generateProject(targetDir, opts) {
  const absTarget = path.resolve(targetDir);
  if (fs.existsSync(absTarget) && fs.readdirSync(absTarget).length > 0 && !opts.force) {
    throw new Error(
      `Hedef klasör boş değil: ${absTarget} (üzerine yazmak için --force kullanın)`
    );
  }

  const allFiles = {
    ...buildFlutterCoreTemplates(opts),
    ...buildSecurityTemplates(opts),
    ...buildArchitectureTemplates(opts),
    ...buildAiGuardrailTemplates(opts),
    ...buildCiTemplates(opts),
  };

  fs.mkdirSync(absTarget, { recursive: true });

  const writtenFiles = [];
  for (const [relPath, content] of Object.entries(allFiles)) {
    const fullPath = path.join(absTarget, relPath);
    fs.mkdirSync(path.dirname(fullPath), { recursive: true });
    fs.writeFileSync(fullPath, content, 'utf8');
    if (relPath.endsWith('.sh')) {
      fs.chmodSync(fullPath, 0o755);
    }
    writtenFiles.push(relPath);
  }

  return {
    targetDir: absTarget,
    files: writtenFiles.sort(),
  };
}
