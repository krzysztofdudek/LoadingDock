// What a run on Linux does not show: a program that a plain laptop lacks, and an option that means something else on macOS.
const MISSING = /(^|[\s;|&(`])(python3?|jq|perl|ruby|gawk|realpath|tac|timeout|setsid|flock|nproc|md5sum|sha256sum|wget)(?=\s|$)/;
const OTHER_ON_MACOS = /readlink\s+-f|sed\s+(-\w*\s+)*(-i|--in-place)|grep\s+(-\w*P|--perl-regexp)|date\s+(-d|--date|--iso-8601)|stat\s+-c|sort\s+-\w*V|find\s.*-printf|echo\s+-[en]|head\s+-c\s*-|xargs\s+(-\w+\s+)*-\w*r|sort\s+(-\w+\s+)*-\w*z|cp\s+(-\w+\s+)*--\w|sed\s[^|;]*\\[+?|]/;

export function check({ files: [file] }) {
  const out = [];
  file.lines.forEach((line, index) => {
    const text = line.replace(/(^|\s)#.*$/, '');
    for (const [pattern, why] of [[MISSING, 'is not on every laptop'], [OTHER_ON_MACOS, 'means something else, or nothing, on macOS']]) {
      const found = pattern.exec(text);
      if (found) out.push({ line: index + 1, message: `${found[0].trim()} ${why}` });
    }
  });
  return out;
}
