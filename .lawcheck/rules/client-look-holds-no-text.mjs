// What a client's computer gives out holds words of closed lists, counts, versions and moments, and no room for a text.
import { TYPES } from './lib/project.mjs';
import { child, textIn, walk } from './lib/tree.mjs';

const FREE = new Set(['string', 'any', 'unknown', 'object']);
const FREE_TYPES = new Set(['String', 'Object', 'Buffer', 'Uint8Array', 'Error']);

export async function check({ files: [file] }) {
  const { root } = await file.tree();
  const text = textIn(file);
  const all = [...walk(root)].map(({ node }) => node);
  // What a function is given does not go out; what a type holds and what a function gives back does.
  const taken = new Set(all.filter((node) => ['function_declaration', 'arrow_function'].includes(node.type))
    .flatMap((node) => [...walk(child(node, 'parameters') ?? child(node, 'parameter'))].map(({ node: one }) => one)));
  // A plain word may be a text that says of what kind it is, such as a version. Under any other name it is a free text again.
  const kinds = new Set(file.is(TYPES.clientLook) ? [] : all.filter((node) => node.type === 'intersection_type' && /\bkind\b/.test(text(node))).flatMap((node) => node.children));
  return all.filter((node) => !taken.has(node) && !kinds.has(node))
    .filter((node) => (node.type === 'predefined_type' && FREE.has(text(node))) || (node.type === 'type_identifier' && FREE_TYPES.has(text(node))))
    .map((node) => ({ line: node.line, message: `can carry any text (${text(node)}) out of a client's computer; use a count, a moment or a word of a closed list` }));
}
