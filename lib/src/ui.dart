import 'dart:io';

/// ANSI styling helpers for clean terminal output (zero dependencies).
class Ansi {
  Ansi._();

  static bool get _supported =>
      stdout.hasTerminal && Platform.environment['NO_COLOR'] == null;

  static String _wrap(String code, String text, [String reset = '0']) =>
      _supported ? '\x1B[${code}m$text\x1B[${reset}m' : text;

  static String bold(String text) => _wrap('1', text, '22');
  static String red(String text) => _wrap('31', text, '39');
  static String green(String text) => _wrap('32', text, '39');
  static String yellow(String text) => _wrap('33', text, '39');
  static String blue(String text) => _wrap('34', text, '39');
  static String cyan(String text) => _wrap('36', text, '39');
  static String gray(String text) => _wrap('90', text, '39');
}

class Ui {
  Ui._();

  static void printBanner(String version) {
    stdout.writeln('');
    stdout.writeln(Ansi.cyan(Ansi.bold('  ╔══════════════════════════════════════════════════════╗')));
    stdout.writeln(
      '${Ansi.cyan(Ansi.bold('  ║'))}${Ansi.bold('   ScaffoldCore (sc)                                  ')}${Ansi.cyan(Ansi.bold('║'))}',
    );
    stdout.writeln(
      '${Ansi.cyan(Ansi.bold('  ║'))}${Ansi.gray('   Flutter Base Repo & AI Security Framework  v$version  ')}${Ansi.cyan(Ansi.bold('║'))}',
    );
    stdout.writeln(Ansi.cyan(Ansi.bold('  ╚══════════════════════════════════════════════════════╝')));
    stdout.writeln('');
  }

  static void section(String title) {
    stdout.writeln('\n${Ansi.bold(Ansi.cyan('▸ $title'))}');
  }

  static void success(String msg) {
    stdout.writeln('${Ansi.green('✓')} $msg');
  }

  static void info(String msg) {
    stdout.writeln('${Ansi.blue('ℹ')} $msg');
  }

  static void warn(String msg) {
    stdout.writeln('${Ansi.yellow('⚠')} $msg');
  }

  static void error(String msg) {
    stderr.writeln('${Ansi.red('✖')} $msg');
  }
}
