import 'dart:io';
import 'config.dart';
import 'templates/ai_guardrails_templates.dart';
import 'templates/architecture_templates.dart';
import 'templates/ci_templates.dart';
import 'templates/flutter_core_templates.dart';
import 'templates/security_templates.dart';
import 'templates/skills_templates.dart';

class GenerationResult {
  const GenerationResult({
    required this.targetDir,
    required this.files,
  });

  final String targetDir;
  final List<String> files;
}

GenerationResult generateProject(String targetDir, ScaffoldOptions opts) {
  final dir = Directory(targetDir).absolute;
  if (dir.existsSync() && dir.listSync().isNotEmpty && !opts.force) {
    throw StateError(
      'Hedef klasör boş değil: ${dir.path} (üzerine yazmak için --force kullanın)',
    );
  }

  final allFiles = <String, String>{
    ...buildFlutterCoreTemplates(opts),
    ...buildSecurityTemplates(opts),
    ...buildArchitectureTemplates(opts),
    ...buildAiGuardrailTemplates(opts),
    ...buildSkillsTemplates(opts),
    ...buildCiTemplates(opts),
  };

  dir.createSync(recursive: true);

  final writtenFiles = <String>[];
  for (final entry in allFiles.entries) {
    final fullPath = '${dir.path}${Platform.pathSeparator}${entry.key}';
    final file = File(fullPath);
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(entry.value);
    if (entry.key.endsWith('.sh') && !Platform.isWindows) {
      Process.runSync('chmod', ['+x', file.path]);
    }
    writtenFiles.add(entry.key);
  }

  writtenFiles.sort();
  return GenerationResult(targetDir: dir.path, files: writtenFiles);
}
