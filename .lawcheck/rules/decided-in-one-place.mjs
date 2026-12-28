import { DECIDED, VERDICT } from './lib/project.mjs';
import { child, textIn, walk } from './lib/tree.mjs';

/** A type that lists the words says nothing about a thing, and neither does a `case`. */
const LISTS = new Set(['switch_case', 'literal_type', 'pair_pattern']);

export async function check({ files: [file] }) {
  const { root } = await file.tree();
  const text = textIn(file);
  /** `word === 'works'` asks. `answer ?? 'works'` and `answer || 'works'` say it when there was no answer. */
  const asks = (parent) => parent?.type === 'binary_expression' && /^\s*[=!]==?\s*$/.test(file.text.slice(child(parent, 'left').end, child(parent, 'right').start));
  const named = (node) => new Set([...walk(node)].filter(({ node: one }) => one.type === 'identifier').map(({ node: one }) => text(one)));
  const out = [];
  for (const { node, parent } of walk(root)) {
    if (['string', 'template_string'].includes(node.type) && !LISTS.has(parent?.type) && !asks(parent) && node.field !== 'key') {
      const word = /^(['"`])(.*)\1$/.exec(text(node))?.[2];
      if (Object.hasOwn(DECIDED, word) && DECIDED[word] !== file.path) out.push({ line: node.line, message: `decides "${word}" by itself; hand what you know to ${DECIDED[word]}, the one file that says it` });
    }
    if (file.path === VERDICT || node.type !== 'call_expression' || text(child(node, 'function')) !== 'wordOf') continue;
    const [expected, came] = child(node, 'arguments')?.children.filter((one) => one.named) ?? [];
    if ([expected, came].some((one) => /\.length$/.test(text(one))) || [...named(expected)].some((name) => named(came).has(name))) out.push({ line: node.line, message: 'counts the answers against the answers that came, so a missing one is never missed; hand over the list of what was expected, such as the checks that the map asks for' });
  }
  return out;
}
