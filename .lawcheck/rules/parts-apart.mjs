import { PARTS } from './lib/project.mjs';

const partOf = (path) => /^src\/([^/]+)\//.exec(path)?.[1];
const isDoor = (path) => /^src\/[^/]+\/(shows|offers)\.ts$/.test(path);

export async function check({ files: [file] }) {
  const mine = partOf(file.path);
  if (mine !== 'shared' && !PARTS.includes(mine)) return [{ message: `"${mine}" is no part of the program; the parts and their order stand in PARTS, .lawcheck/rules/lib/project.mjs, and only the drawing board adds one` }];
  const { uses } = await file.uses();
  return (uses ?? []).filter((use) => use.kind === 'file').flatMap(({ file: path, line }) => {
    const other = partOf(path);
    if (other === mine || other === 'shared' || !PARTS.includes(other)) return [];
    if (PARTS.indexOf(other) > PARTS.indexOf(mine)) return [{ line, message: `${mine} stands before ${other} and may not use it; let ${other} hand in what is needed` }];
    return isDoor(path) ? [] : [{ line, message: `reaches into the part ${other}, ${path}; its shows.ts and offers.ts are the ways in` }];
  });
}
