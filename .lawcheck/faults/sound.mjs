// One small correct file for each type of the law. They are no part of the program: plant.mjs writes them into an empty
// folder beside the law, checks that the law leaves them alone, and plants each fault among them.

export const SOUND = {
  'src/shared/words/verdict.ts': `
export type Word = 'works' | 'broken' | 'waits';
/** Goes through what was expected and not through what came, so a look without an answer is broken. */
export function wordOf(expected: readonly string[], came: ReadonlyMap<string, Word>): Word {
  const words = expected.map((look) => came.get(look) ?? 'broken');
  if (!words.length || words.includes('broken')) return 'broken';
  return words.includes('waits') ? 'waits' : 'works';
}`,
  'src/shared/words/count.ts': `
export type Count = number & { readonly kind: 'count' };`,
  'src/shared/words/version.ts': `
export type Version = string & { readonly kind: 'version' };
export const isVersion = (text: string): text is Version => /^\\d+(\\.\\d+){0,2}$/.test(text);`,
  'src/shared/domain/fault.ts': `
/** What only a defect can cause. Nobody catches it but the door. */
export const fault = (what: string) => Object.assign(new Error(what), { name: 'Fault' });`,
  'src/shared/domain/result.ts': `
export type Refusal = { ok: false; refused: string };
export type Result<T> = { ok: true; value: T } | Refusal;
export const refuse = (refused: string): Refusal => ({ ok: false, refused });
export const done = <T>(value: T): Result<T> => ({ ok: true, value });`,
  'src/shared/ports/clock.ts': `
export type ClockLook = { now(): string };
export type Clock = ClockLook & { at(moment: string, ring: () => Promise<void>): void };`,
  'src/shared/adapters/clock/system.ts': `
import type { Clock } from '../../ports/clock.ts';
export const systemClock = (): Clock => ({ now: () => new Date().toISOString(), at: (moment, ring) => { setTimeout(ring, Date.parse(moment) - Date.now()); } });`,

  'src/manifests/domain/manifest.ts': `
import { refuse, type Result, done } from '../../shared/domain/result.ts';
export type Manifest = { name: string; version: string; looks: readonly string[] };
export function readManifest(text: string): Result<Manifest> {
  try { return done(JSON.parse(text) as Manifest); } catch { /* an author's file may hold anything */ return refuse('cannot be read'); }
}`,
  'src/manifests/ports/shelf.ts': `
import type { Manifest } from '../domain/manifest.ts';
export type ShelfLook = { here(): Promise<readonly Manifest[]> };
export type Shelf = ShelfLook & { put(brick: Manifest): Promise<'put' | 'no room'> };`,
  'src/manifests/adapters/shelf/folders.ts': `
import { readFile, readdir } from 'node:fs/promises';
import { join } from 'node:path';
import { replaceFile } from '../../../careful/files.ts';
import type { Manifest } from '../../domain/manifest.ts';
import type { Shelf } from '../../ports/shelf.ts';
export const folderShelf = (folder: string): Shelf => ({
  here: async () => Promise.all((await readdir(folder)).map(async (name) => JSON.parse(await readFile(join(folder, name, 'manifest.json'), 'utf8')) as Manifest)),
  put: async (brick) => { await replaceFile(join(folder, brick.name, 'manifest.json'), JSON.stringify(brick)); return 'put'; },
});`,
  'src/manifests/looks/versions-here.ts': `
import type { ShelfLook } from '../ports/shelf.ts';
export const versionsHere = async (shelf: ShelfLook) => (await shelf.here()).map(({ name, version }) => ({ name, version }));`,
  'src/manifests/acts/put-version.ts': `
import { done, refuse, type Result } from '../../shared/domain/result.ts';
import type { Manifest } from '../domain/manifest.ts';
import type { Shelf } from '../ports/shelf.ts';
export async function putVersion(shelf: Shelf, brick: Manifest): Promise<Result<Manifest>> {
  return await shelf.put(brick) === 'put' ? done(brick) : refuse('there is not enough room');
}`,
  'src/manifests/shows.ts': `
export type { Manifest } from './domain/manifest.ts';
export type { ShelfLook } from './ports/shelf.ts';
export { versionsHere } from './looks/versions-here.ts';`,
  'src/manifests/offers.ts': `
export type { Shelf } from './ports/shelf.ts';
export { putVersion } from './acts/put-version.ts';`,

  'src/work/domain/plan.ts': `
import type { Manifest } from '../../manifests/shows.ts';
export type Plan = { changes: readonly { from: string; to: Manifest }[]; doors: readonly number[] };`,
  'src/work/domain/needs-a-yes.ts': `
import type { Plan } from './plan.ts';
export type Reason = 'goes for good' | 'costs' | 'a new door' | 'only you can choose';
/** Nothing else waits for a yes. */
export const reasonsOf = ({ doors }: Plan): readonly Reason[] => doors.length ? ['a new door'] : [];`,
  'src/work/looks/what-would-change.ts': `
import { versionsHere, type Manifest, type ShelfLook } from '../../manifests/shows.ts';
import type { ClockLook } from '../../shared/ports/clock.ts';
export async function whatWouldChange(ports: { shelf: ShelfLook; clock: ClockLook }, wanted: Manifest) {
  const here = await versionsHere(ports.shelf);
  return { made: ports.clock.now(), from: here.find(({ name }) => name === wanted.name)?.version ?? 'nothing', to: wanted };
}`,
  'src/work/acts/do-plan.ts': `
import { putVersion, type Shelf } from '../../manifests/offers.ts';
import type { Plan } from '../domain/plan.ts';
export async function doPlan(shelf: Shelf, plan: Plan) {
  for (const { to } of plan.changes) { const put = await putVersion(shelf, to); if (!put.ok) return put; }
  return { ok: true as const, value: plan.changes.length };
}`,
  'src/work/pages/plan.ts': `
import type { Plan } from '../domain/plan.ts';
export const planPage = (plan: Plan): readonly string[] => ['Plan', ...plan.changes.map(({ from, to }) => \`  changes   \${to.name} \${from} -> \${to.version}\`)];`,
  'src/checks/client-look.ts': `
import type { Count } from '../shared/words/count.ts';
import type { Word } from '../shared/words/verdict.ts';
import { isVersion, type Version } from '../shared/words/version.ts';
export type OfBrick = { version: Version; word: Word; openSteps: Count };
export type ClientLook = { form: 1; bricks: ReadonlyMap<Count, OfBrick> };
/** What a function is given does not go out, so it may be a text. */
export const versionOf = (text: string): Version | undefined => isVersion(text) ? text : undefined;`,


  'src/careful/programs.ts': `
import { execFile } from 'node:child_process';
export const start = (program: string, args: readonly string[], limit: number) => new Promise<{ ends: number; prints: string }>((resolve) => {
  const child = execFile(program, args, { timeout: limit, shell: false }, (error, prints) => resolve({ ends: error ? 1 : 0, prints }));
  child.stdin?.end();
});`,
  'src/careful/files.ts': `
import { open, rename, writeFile } from 'node:fs/promises';
import { dirname } from 'node:path';
/** After a power cut either the old file is there or the new one, whole. */
export async function replaceFile(path: string, text: string) {
  await writeFile(\`\${path}.new\`, text, { flush: true });
  await rename(\`\${path}.new\`, path);
  const folder = await open(dirname(path));
  try { await folder.sync(); } finally { await folder.close(); }
}`,

  'src/app.ts': `
import { doPlan } from './work/acts/do-plan.ts';
import type { Plan } from './work/domain/plan.ts';
import type { Shelf } from './manifests/ports/shelf.ts';
export const makeComputer = (ports: { shelf: Shelf }) => ({ doPlan: (plan: Plan) => doPlan(ports.shelf, plan) });
export type Computer = ReturnType<typeof makeComputer>;`,
  'src/doors/terminal.ts': `
import type { Computer } from '../app.ts';
import { planPage } from '../work/pages/plan.ts';
export async function typed(computer: Computer, words: readonly string[]): Promise<{ lines: readonly string[]; ends: 0 | 1 | 2 | 3 }> {
  if (words[0] !== 'do') return { lines: ['Refused: there is no such command.'], ends: 3 };
  const plan = { changes: [], doors: [] };
  const result = await computer.doPlan(plan);
  return result.ok ? { lines: planPage(plan), ends: 0 } : { lines: [result.refused], ends: 3 };
}`,
  'src/main.ts': `
import { makeComputer } from './app.ts';
import { folderShelf } from './manifests/adapters/shelf/folders.ts';
import { typed } from './doors/terminal.ts';
const { lines, ends } = await typed(makeComputer({ shelf: folderShelf(process.platform === 'darwin' ? '/tmp/mac' : '/tmp/linux') }), process.argv.slice(2));
console.log(lines.join('\\n'));
process.exitCode = ends;`,
  'install/install': `#!/bin/sh
# Puts Loading Dock on this computer.
set -eu

VERSION=1.0.0

say() { printf '%s\\n' "$1"; }

main() {
  say "Loading Dock $VERSION"
}

main "$@"`,
  'install/start': `#!/bin/sh
root=\${0%/*}
if [ "$1" = round ] && [ -s "$root/former" ]; then
  rm "$root/try1" 2>/dev/null || rm "$root/try2" 2>/dev/null || rm "$root/try3" 2>/dev/null || mv -f "$root/former" "$root/current"
fi
version=$(cat "$root/current")
exec "$root/$version/node" "$root/$version/main.ts" "$@"`,
  'install/linux/loading-dock.timer': `[Timer]
OnStartupSec=60
OnUnitInactiveSec=300

[Install]
WantedBy=timers.target`,
  'install/linux/loading-dock.service': `[Service]
Type=oneshot
ExecStart=%h/.local/share/loading-dock/start round`,
  'new-map/Map.json': `{ "form": 1, "bricks": { "house-rules": { "version": "0.1.0", "on": [] } } }`,
  'Manifests/Copies/0.2.0.json': `{
  "form": 1,
  "title": "Copies",
  "files": { "git": "https://github.com/example/copies", "commit": "3b1f9c04d7e25a688fc0912be47d5a03c6e8174f" },
  "programs": { "copies": ["node", "src/copies.ts"] },
  "everywhere": { "services": { "copies": { "run": ["copies"] } }, "check": ["copies", "check"] }
}`,

  'Manifests/Day Book/1.0.0.json': `{ "form": 1, "title": "Day Book", "files": { "git": "https://github.com/example/day-book", "commit": "c07d1e5b92fa3648d1075be39ac26f480b13e7d9" } }`,

  'bricks/guards/lib/judge.ts': `
export type Rule = { refuse: string; why: string };
/** The first rule that a message breaks. The rules come from the person and the areas; none stands here. */
export const broken = (rules: readonly Rule[], message: string) => rules.find(({ refuse }) => message.includes(refuse));`,
  'bricks/guards/bin/check.ts': `
import { readFileSync } from 'node:fs';
import { broken, type Rule } from '../lib/judge.ts';
const { rules } = JSON.parse(readFileSync(process.argv[2] ?? '', 'utf8')) as { rules: readonly Rule[] };
process.exitCode = broken(rules, '') ? 1 : 0;`,

  'sim/pace.ts': `
export type Pace = { take(operation: string): Promise<void> };
export const atOnce = (): Pace => ({ take: async () => {} });`,
  'sim/things/invented-computer.ts': `
import type { Pace } from '../pace.ts';
export type InventedComputer = { name: string; asleep: boolean; roomGb: number; files: Map<string, string>; pace: Pace };`,
  'sim/bricks/copies.ts': `
import type { InventedComputer } from '../things/invented-computer.ts';
export const copies = { check: (on: InventedComputer) => on.files.has('/srv/copies') ? 'works    a copy is there' : 'broken   a copy is there' };`,
  'sim/ports/shared/clock.ts': `
import type { Clock } from '../../../src/shared/ports/clock.ts';
export const heldClock = (now: string): Clock => ({ now: () => now, at: () => {} });`,
  'sim/ports/manifests/shelf.ts': `
import type { Manifest } from '../../../src/manifests/domain/manifest.ts';
import type { Shelf } from '../../../src/manifests/ports/shelf.ts';
import type { InventedComputer } from '../../things/invented-computer.ts';
export function inventedShelf(on: InventedComputer): Shelf {
  const bricks: Manifest[] = [];
  return { here: async () => bricks, put: async (brick) => { if (on.roomGb < 1) return 'no room'; bricks.push(brick); return 'put'; } };
}`,
  'sim/world.ts': `
import { makeComputer } from '../src/app.ts';
import { typed } from '../src/doors/terminal.ts';
import { copies } from './bricks/copies.ts';
import { atOnce } from './pace.ts';
import { inventedShelf } from './ports/manifests/shelf.ts';
export function openWorld(names: readonly string[]) {
  const all = new Map(names.map((name) => { const on = { name, asleep: false, roomGb: 100, files: new Map(), pace: atOnce() }; return [name, { on, computer: makeComputer({ shelf: inventedShelf(on) }) }] as const; }));
  return { bricks: { copies }, type: (name: string, words: readonly string[]) => { const at = all.get(name); return at && typed(at.computer, words); } };
}`,
  'sim/worlds/quill.ts': `
import { openWorld } from '../world.ts';
/** The computers of docs/design.md. */
export const quill = () => openWorld(['Desk', 'Attic', 'Booth']);
export const networkEndsWith = 'example.com';`,
  'sim/main.ts': `
import { quill } from './worlds/quill.ts';
const answer = await quill().type('Desk', process.argv.slice(2));
console.log(answer?.lines.join('\\n'));`,

  'test/behaviour/work/do.test.ts': `
import assert from 'node:assert/strict';
import test from 'node:test';
import { quill } from '../../../sim/worlds/quill.ts';
test('a plan is done', async () => { assert.equal((await quill().type('Desk', ['do']))?.ends, 0); });`,
  'test/design/part-02.test.ts': `
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';
import { quill } from '../../sim/worlds/quill.ts';
const page = readFileSync('docs/design.md', 'utf8');
test('part 2 prints what the page shows', async () => { const answer = await quill().type('Desk', ['do']); assert.ok(page.includes(answer?.lines[0] ?? '')); });`,
  'test/contracts/shared/clock.test.ts': `
import assert from 'node:assert/strict';
import test from 'node:test';
import { heldClock } from '../../../sim/ports/shared/clock.ts';
import { systemClock } from '../../../src/shared/adapters/clock/system.ts';
import type { Clock } from '../../../src/shared/ports/clock.ts';
function contract(side: string, make: () => Clock) { test(\`\${side} clock: says the moment in UTC\`, () => { assert.match(make().now(), /Z$/); }); }
contract('simulated', () => heldClock('2027-03-02T10:09:00.000Z'));
contract('real', () => systemClock());`,
  'test/contracts/manifests/shelf.test.ts': `
import assert from 'node:assert/strict';
import { mkdtemp } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import test from 'node:test';
import { atOnce } from '../../../sim/pace.ts';
import { inventedShelf } from '../../../sim/ports/manifests/shelf.ts';
import { folderShelf } from '../../../src/manifests/adapters/shelf/folders.ts';
import type { Shelf } from '../../../src/manifests/ports/shelf.ts';
function contract(side: string, make: () => Promise<Shelf>) { test(\`\${side} shelf: is empty at first\`, async () => { assert.deepEqual(await (await make()).here(), []); }); }
contract('simulated', async () => inventedShelf({ name: 'Desk', asleep: false, roomGb: 9, files: new Map(), pace: atOnce() }));
contract('real', async () => folderShelf(await mkdtemp(join(tmpdir(), 'shelf-'))));`,
  'test/whole/start.test.ts': `
import assert from 'node:assert/strict';
import test from 'node:test';
import { ran } from '../driver/program.ts';
test('it says its version', async () => { assert.equal(await ran(['--version']), 0); });`,
  'test/model/cut-off.test.ts': `
import assert from 'node:assert/strict';
import test from 'node:test';
const walk = (cutAt: number) => { const done = new Set<string>(); for (let act = 0; act < 3; act++) if (act !== cutAt) done.add(String(act)); for (const act of ['0', '1', '2']) done.add(act); return done.size; };
test('every cut ends as without the cut', () => { for (let at = 0; at < 3; at++) assert.equal(walk(at), 3); });`,
  'test/bricks/guards/judge.test.ts': `
import assert from 'node:assert/strict';
import test from 'node:test';
import { broken } from '../../../bricks/guards/lib/judge.ts';
test('a message that breaks a rule is found', () => { assert.equal(broken([{ refuse: 'tallow', why: 'a private word' }], 'Mend the tallow player')?.why, 'a private word'); });`,
  'test/driver/program.ts': `
import { spawn } from 'node:child_process';
export const ran = (args: readonly string[]) => new Promise<number | null>((resolve) => { spawn(process.execPath, args).once('close', resolve); });`,
  'test/saved/record-1.json': `{ "form": 1, "open": { "brick": "front-desk", "from": "0.2.0", "to": "0.3.0", "passedBefore": true } }`,
  'README.md': `# Loading Dock

Sets up computers from one map.`,
  'test/run.mjs': `
console.log('runs the tests');`,
  'docs/design.md': `# Design

Attic is \`attic.example.ts.net\`. A plan changes nothing.`,
};
