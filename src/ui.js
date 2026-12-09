// ANSI styling helpers for clean terminal output (zero dependencies)

const isColorSupported = process.stdout.isTTY && !process.env.NO_COLOR;

const wrap = (code, reset = 0) => (text) =>
  isColorSupported ? `\x1b[${code}m${text}\x1b[${reset}m` : String(text);

export const c = {
  bold: wrap(1, 22),
  dim: wrap(2, 22),
  red: wrap(31, 39),
  green: wrap(32, 39),
  yellow: wrap(33, 39),
  blue: wrap(34, 39),
  magenta: wrap(35, 39),
  cyan: wrap(36, 39),
  white: wrap(37, 39),
  gray: wrap(90, 39),
};

export function printBanner(version) {
  console.log('');
  console.log(c.cyan(c.bold('  ╔══════════════════════════════════════════════════════╗')));
  console.log(c.cyan(c.bold('  ║')) + c.bold('   scaffoldCore (sc)                                  ') + c.cyan(c.bold('║')));
  console.log(c.cyan(c.bold('  ║')) + c.gray(`   Flutter Base Repo & AI Security Framework  v${version}  `) + c.cyan(c.bold('║')));
  console.log(c.cyan(c.bold('  ╚══════════════════════════════════════════════════════╝')));
  console.log('');
}

export function section(title) {
  console.log(`\n${c.bold(c.cyan(`▸ ${title}`))}`);
}

export function success(msg) {
  console.log(`${c.green('✓')} ${msg}`);
}

export function info(msg) {
  console.log(`${c.blue('ℹ')} ${msg}`);
}

export function warn(msg) {
  console.log(`${c.yellow('⚠')} ${msg}`);
}

export function error(msg) {
  console.error(`${c.red('✖')} ${msg}`);
}
