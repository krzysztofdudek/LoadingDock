import { FILES } from './lib/project.mjs';
import { child, sourcesOf, textIn, walk } from './lib/tree.mjs';

const FS = /^(node:)?fs(\/promises)?$/;
/** Programs that delete or write what they are given. `tar`, `git` and `docker` look after their own things. */
const CHANGES = /^(\/\S*\/)?(rm|rmdir|unlink|shred|truncate|dd|mv|cp|tee|install|ln)$/;
const READS = /^(readFile|readdir|readlink|realpath|stat|lstat|statfs|access|exists|watch|createReadStream|constants)(Sync)?$/;

export async function check({ files: [file] }) {
  if (file.path === FILES) return [];
  const { root } = await file.tree();
  const text = textIn(file);
  const say = `${FILES} writes beside, renames in one move and deletes only what it is given by name`;
  const out = (await sourcesOf(file)).filter(({ name }) => FS.test(name ?? '')).filter(({ line }) => ![...walk(root)].some(({ node }) => node.type === 'import_statement' && node.line <= line && child(node, 'source')?.line === line && [...walk(node)].some(({ node: one }) => one.type === 'named_imports')))
    .map(({ line }) => ({ line, message: `takes the whole module for files; name what you read. ${say}` }));
  for (const { node } of walk(root)) {
    if (node.type !== 'import_statement' || !FS.test(text(child(node, 'source')).slice(1, -1))) continue;
    for (const { node: one } of walk(node)) if (one.type === 'import_specifier' && !READS.test(text(child(one, 'name')))) out.push({ line: one.line, message: `changes files by itself with ${text(child(one, 'name'))}; ${say}` });
  }
  for (const { node } of walk(root)) {
    if (node.type !== 'call_expression' || !/(^|\.)start$/.test(text(child(node, 'function')))) continue;
    const first = child(node, 'arguments')?.children.find(({ named }) => named);
    if (CHANGES.test(text(first).slice(1, -1))) out.push({ line: node.line, message: `changes files by the program ${text(first)}; ${say}` });
  }
  return out;
}
