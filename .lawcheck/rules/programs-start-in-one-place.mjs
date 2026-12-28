import { PROGRAMS } from './lib/project.mjs';
import { child, sourcesOf, textIn, walk } from './lib/tree.mjs';

const SHELL = /['"`](\/(usr\/)?bin\/)?(ba|z|da|k)?sh['"`]/;
const TEXT = /['"`]-[a-z]*c['"`]/;
const NO_LIMIT = /^(0[\d_]*|-.*|Infinity|Number\.POSITIVE_INFINITY)$/;

export async function check({ files: [file] }) {
  const { root } = await file.tree();
  const text = textIn(file);
  const out = [];
  if (file.path !== PROGRAMS) for (const { line, name } of await sourcesOf(file)) if (/^(node:)?child_process$/.test(name ?? '')) out.push({ line, message: `starts programs by itself; call start() of ${PROGRAMS}, which gives a list of arguments, an empty input and a limit` });
  for (const { node, parent } of walk(root)) {
    if (/identifier/.test(node.type) && ['exec', 'execSync'].includes(text(node)) && ['import_specifier', 'member_expression', 'call_expression'].includes(parent?.type) && text(child(parent, 'object')) !== 'pattern' && file.path === PROGRAMS) out.push({ line: node.line, message: `uses ${text(node)}, which gives a text to a shell; start a program with a list of arguments` });
    if (node.type === 'pair' && text(child(node, 'key')) === 'shell' && text(child(node, 'value')) !== 'false') out.push({ line: node.line, message: 'starts a shell; start the program itself with a list of arguments' });
    if (node.type === 'call_expression' && SHELL.test(text(child(node, 'arguments'))) && TEXT.test(text(child(node, 'arguments')))) out.push({ line: node.line, message: 'gives a text to a shell; start the program itself with a list of arguments' });
    if (node.type === 'call_expression' && /(^|\.)start$/.test(text(child(node, 'function'))) && NO_LIMIT.test(text(child(node, 'arguments')?.children.filter(({ named }) => named)[2]))) out.push({ line: node.line, message: 'starts a program with no limit, because 0 means none; say after how many milliseconds it has to end' });
  }
  return out;
}
