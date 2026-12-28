import { readFileSync } from 'node:fs';
import { TYPES } from './lib/project.mjs';

/** A manifest without `files` is of an agent program or the like, and the program has to know some of those by name. */
const namesIn = (repo) => [...new Set(repo.filesOf(TYPES.manifest).filter((path) => /"files"\s*:/.test(readFileSync(path, 'utf8'))).map((path) => path.split('/').at(-2)))];

export function check({ files: [file], repo }) {
  const names = namesIn(repo);
  /** `front-desk`, `front_desk`, `frontDesk` and `Front Desk` are one name. One word alone may be a word of every day, so it counts only in quotes or as a folder. */
  const patterns = names.map((name) => (name.includes(' ') ? new RegExp(`(?<![a-z])${name.replaceAll(' ', '[-_ ]?')}(?![a-z])`, 'i') : new RegExp(`['"\`/]${name}['"\`/]`, 'i')));
  return file.lines.flatMap((text, index) => {
    const found = names.find((_, at) => patterns[at].test(text));
    return found ? [{ line: index + 1, message: `names the brick "${found}"; what is special about it stands in its manifest, in a field that any manifest may have` }] : [];
  });
}
