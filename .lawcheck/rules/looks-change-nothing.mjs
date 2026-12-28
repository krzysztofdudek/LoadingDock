// Each port has two types: `ShelfLook` holds what only reads, `Shelf` holds everything. A look may name only the first,
// and the first takes no bare text: a command or a path that may be anything can change something.
import { TYPES } from './lib/project.mjs';
import { child, textIn, walk } from './lib/tree.mjs';

const SPECIFIERS = new Set(['import_specifier', 'export_specifier']);

export async function check({ files: [file] }) {
  const [{ root }, { uses }] = [await file.tree(), await file.uses()];
  const text = textIn(file);
  if (file.type === TYPES.port) {
    return [...walk(root)].filter(({ node }) => ['type_alias_declaration', 'interface_declaration'].includes(node.type) && text(child(node, 'name')).endsWith('Look'))
      .flatMap(({ node }) => [...walk(node)]).filter(({ node }) => node.type === 'formal_parameters')
      .flatMap(({ node }) => [...walk(node)]).filter(({ node }) => node.type === 'predefined_type' && text(node) === 'string')
      .map(({ node }) => ({ line: node.line, message: 'lets a look hand over any text; take a word of a closed list, or a type of the domain that says what it is' }));
  }
  const lines = new Set((uses ?? []).filter((use) => use.kind === 'file' && use.type === TYPES.port).map(({ line }) => line));
  const out = [];
  for (const { node } of walk(root)) {
    if (!['import_statement', 'export_statement', 'call_expression'].includes(node.type)) continue;
    const isImport = node.type === 'call_expression' ? text(child(node, 'function')) === 'import' : child(node, 'source');
    if (!isImport || ![...walk(node)].some(({ node: one }) => lines.has(one.line))) continue;
    const names = [...walk(node)].filter(({ node: one }) => SPECIFIERS.has(one.type)).map(({ node: one }) => text(child(one, 'name')));
    if (!names.length) out.push({ line: node.line, message: 'takes a whole port; name the type that ends with Look' });
    for (const name of names) if (!name.endsWith('Look')) out.push({ line: node.line, message: `takes ${name}, which can change something; take ${name}Look, or do this in acts/` });
  }
  return out;
}
