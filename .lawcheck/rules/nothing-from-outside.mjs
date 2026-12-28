import { PURE_PACKAGES } from './lib/allowed.mjs';
import { isOwn, outsideNamesOf, sourcesOf } from './lib/tree.mjs';

export async function check({ files: [file] }) {
  const imports = (await sourcesOf(file)).filter(({ name }) => name === null || (!isOwn(name) && !PURE_PACKAGES.includes(name)));
  return [
    ...imports.map(({ line, name }) => ({ line, message: name === null ? 'imports a module by a computed name; name it, so the law can see where it leads' : `imports ${name}; put it behind a port, and import it in the port's adapter` })),
    ...(await outsideNamesOf(file)).map(({ line, name }) => ({ line, message: `reaches ${name}; take what you need from a port or an argument` })),
  ];
}
