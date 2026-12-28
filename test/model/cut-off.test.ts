// The rules of docs/architecture.md, part 7, followed on one invented computer and cut before, during and after every act.
// It proves the rules and not the program, and it uses nothing of the program.
import assert from 'node:assert/strict';
import test from 'node:test';

type Brick = { version: string; port: number | 'bad'; queue?: string };
/** What the map says of the brick. `null` says that it goes. */
type Wish = Brick | null;
type Things = Record<string, string | null>;
/** Acts that leave nothing to look at. So they have a second line, once they are done. */
type Unseen = 'restart' | 'before_removal' | 'undo';
type Done = { is: 'done'; has?: Brick; stands: Things; failed: string | null; before: Things; oldest: string; used: number[] };
type Line =
  | { is: 'open'; to: string; passed: boolean }
  | { is: 'act'; thing: string; was: string | null; to: string | null; by?: number }
  | { is: 'does' | 'did'; what: Unseen }
  | { is: 'going back' }
  | Done;
type Computer = {
  disk: Things; runs: Things; queues: string[]; network: boolean; record: Line[];
  /** Whether the computers before it have the new version. */
  turn: boolean;
  answers: { doors: string[]; replace: { thing: string; value: string; at: number }[]; leave: boolean };
  /** What fails when it is tried: things that cannot be set, files with another sum, the command of `before_removal`. */
  cannot: string[];
  /** An agent program has kept a plugin that should have gone. */
  isPluginLeft: boolean;
  /** Whether a version was started once more after its way back had begun. */
  startedAgain: boolean;
  starts: number; unsound: boolean;
  /** The oldest version that can read the data, whether some of it is there, and whether an older one was started on it. */
  data: string; isDataThere: boolean; spoiled: boolean;
};
type Kind = 'killed' | 'power';

const VERSIONS: Record<string, { good: boolean; backTo?: string; step?: boolean; needs?: string; hasABadPlugin?: boolean }> = {
  '1': { good: true }, '2': { good: true }, '3': { good: false }, '4': { good: false, backTo: '4' }, '5': { good: false, step: true }, '6': { good: true, needs: 'page' }, '7': { good: true, backTo: '7' }, '8': { good: true, hasABadPlugin: true },
};
/** The rules that a hurried builder would leave out, so that a walk can be tried without each. */
const RULES = {
  keepsPassedBefore: true, owesARestart: true, saysWhenDone: true, marksWhatFailed: true, forgetsTheMark: true, checksTheOldOneToo: true, staysOnTheWayBack: true, leavesTheWayBack: true,
  leavesFirst: true, goesBackwards: true, asksBeforeItBegins: true, usesAnAnswerOnce: true, closesAtOnce: true, holdsWhatItHas: true, keepsTheOldest: true, fetchesFirst: true, pluginStopsNothing: true, readsThePluginsErrors: true, marksWhatStays: true, unmarksWhatWorks: true, holdsThingByThing: true, forgetsWithTheData: true,
};
type Rules = typeof RULES;

/** What comes, comes in this order. What goes, goes first and backwards, so nothing stands without what it stands on. */
const ORDER = ['folder', 'settings', 'current', 'unit', 'command', 'door', 'plugin'];
const kindOf = (thing: string) => thing.split(' ')[0];
const inOrder = (things: string[]) => things.toSorted((a, b) => ORDER.indexOf(kindOf(a)) - ORDER.indexOf(kindOf(b)));
const keyOf = (wish: Wish) => JSON.stringify(wish);
const queueOf = ({ disk }: Computer) => JSON.parse(disk.settings ?? '{}').queue as string | undefined;

/** Everything of Loading Dock's that stands on the computer when the wish is met. */
function thingsOf(wish: Wish | undefined): Things {
  if (!wish) return {};
  const { version, port, queue } = wish;
  return { [`folder ${version}`]: 'ours', settings: JSON.stringify({ port, queue }), current: version, 'unit service': 'ours', ...(queue && { 'unit receiver': 'ours' }), command: 'ours', [`door ${port}`]: 'open', plugin: version };
}

const units = (disk: Things) => Object.keys(disk).filter((thing) => kindOf(thing) === 'unit');
/** What the system does by itself when it starts, and what Loading Dock has it do. */
function startServices(computer: Computer) {
  const { disk } = computer;
  computer.runs = Object.fromEntries(units(disk).sort().map((unit) => [unit, `${disk.current} ${disk.settings}`]));
  if (!disk.current || !units(disk).length) return;
  computer.spoiled ||= disk.current < computer.data;
  computer.data = VERSIONS[disk.current].backTo ?? computer.data;
  computer.isDataThere = true;
}
/** Whether each thing stands on what it needs. The power may go at any moment, and then this is what starts. */
const isSound = ({ disk, isPluginLeft }: Computer) => (!disk.current || Boolean(disk[`folder ${disk.current}`]))
  && (!units(disk).length || Boolean(disk.current && disk.settings))
  && (disk.command !== 'ours' || Boolean(disk.current))
  && (!Object.keys(disk).some((thing) => kindOf(thing) === 'door') || 'unit service' in disk)
  && (!disk.plugin || disk.command === 'ours' || isPluginLeft);

function check({ disk, runs, queues, network }: Computer, rules: Rules = RULES): boolean {
  if (!network) return false;
  if (disk.command === 'theirs') return !units(disk).length;
  if (!disk.current || !disk.settings || disk.command !== 'ours' || !units(disk).length) return false;
  if (rules.readsThePluginsErrors && disk.plugin && VERSIONS[disk.plugin].hasABadPlugin) return false;
  const { port, queue } = JSON.parse(disk.settings);
  return VERSIONS[disk.current].good && port !== 'bad' && disk[`door ${port}`] === 'open' && (!queue || queues.includes(queue)) && units(disk).every((unit) => runs[unit] === `${disk.current} ${disk.settings}`);
}

class Cut extends Error {}
class Failed extends Error {}
/** Does what it is given, one act after the other, and stops the program or the computer at the one it was told. */
class Hands {
  ticks = 0;
  acts = 0;
  computer: Computer;
  cutAt: number;
  kind: Kind;
  trouble?: (computer: Computer) => void;
  constructor(computer: Computer, cutAt = 0, kind: Kind = 'killed') { this.computer = computer; this.cutAt = cutAt; this.kind = kind; }
  tick() {
    this.computer.unsound ||= !isSound(this.computer);
    this.ticks += 1;
    if (this.ticks !== this.cutAt) return;
    if (this.kind === 'power') startServices(this.computer);
    throw new Cut();
  }
  /** Written down first, then done. */
  act(line: Line, does: () => void = () => {}) {
    this.tick();
    if (line.is === 'done') this.computer.record = [line];
    else this.computer.record.push(line);
    if (line.is === 'open') this.trouble?.(this.computer);
    this.tick();
    does();
    this.tick();
    this.acts += 1;
  }
}

/** One round of Loading Dock for this brick. */
function round(computer: Computer, wanted: Wish, hands: Hands, rules: Rules = RULES) {
  const { disk, answers } = computer;
  const lines = () => computer.record.slice(computer.record.findLastIndex(({ is }) => is === 'done') + 1);
  let done: Done = computer.record.find((line) => line.is === 'done') ?? { is: 'done', stands: {}, failed: null, before: {}, oldest: '0', used: [] };
  const note = (more: Partial<Done>) => { done = { ...done, ...more }; hands.act(done); };
  const open = lines().findLast((line) => line.is === 'open');
  const look = (thing: string) => disk[thing] ?? null;
  const actsOn = () => lines().filter((line) => line.is === 'act');
  /** What stood there when this change began: the first line about a thing says it. */
  const atTheStart = () => actsOn().reduceRight<Things>((all, { thing, was }) => ({ ...all, [thing]: was }), {});
  const answerFor = (thing: string) => answers.replace.find(({ thing: about, value, at }) => about === thing && value === look(thing) && !(rules.usesAnAnswerOnce && done.used.includes(at)))?.at;
  const set = (thing: string, to: string | null) => {
    if (look(thing) === to) return;
    hands.act({ is: 'act', thing, was: look(thing), to, by: answerFor(thing) }, () => {
      if ((to !== null || thing === 'plugin') && computer.cannot.some((one) => one === thing || one === kindOf(thing))) { computer.isPluginLeft ||= to === null; throw new Failed(thing); }
      if (to === null) { delete disk[thing]; delete computer.runs[thing]; } else disk[thing] = to;
    });
  };
  /** An agent program that does not take a plugin, or does not give it back, stops nothing. The next round tries again. */
  const change = (thing: string, to: string | null) => { if (fails(() => set(thing, to)) && !(thing === 'plugin' && rules.pluginStopsNothing)) throw new Failed(thing); };
  /** First goes what goes, then comes what comes. */
  const setAll = (aim: Things, stays: Things) => {
    const all = inOrder(Object.keys(aim).filter((thing) => kindOf(thing) !== 'folder'));
    const goes = all.filter((thing) => !(thing in stays));
    for (const thing of rules.goesBackwards ? goes.toReversed() : goes) change(thing, aim[thing]);
    const comes = all.filter((thing) => thing in stays && (kindOf(thing) !== 'door' || answers.doors.includes(thing)));
    const isAfterServices = (thing: string) => ORDER.indexOf(kindOf(thing)) > ORDER.indexOf('unit');
    for (const thing of comes.filter((one) => !isAfterServices(one))) change(thing, aim[thing]);
    if (Object.keys(stays).length) restart();
    for (const thing of comes.filter(isAfterServices)) change(thing, aim[thing]);
  };
  const once = (what: Unseen, does: () => void) => { hands.act({ is: 'does', what }, does); if (rules.saysWhenDone) hands.act({ is: 'did', what }); };
  const last = (...whats: Unseen[]) => lines().findLast((line) => (line.is === 'does' || line.is === 'did') && whats.includes(line.what)) as { is: string; what: Unseen } | undefined;
  const hasTurnedBack = () => lines().findLastIndex(({ is }) => is === 'going back') > lines().findLastIndex(({ is }) => is === 'open');
  const isTheOneTried = () => { const tried = thingsOf(JSON.parse(lines().findLast((line) => line.is === 'open')!.to)); return tried.current === disk.current && tried.settings === disk.settings; };
  /** It is owed as long as a line about settings, the version or a service stands behind the last one that says it is done. */
  const restart = () => {
    const isAbout = (line: Line) => line.is === 'act' && ['settings', 'current', 'unit'].includes(kindOf(line.thing));
    const isDone = (line: Line) => line.is === (rules.saysWhenDone ? 'did' : 'does') && line.what === 'restart';
    const owed = rules.owesARestart ? lines().findLastIndex(isAbout) > lines().findLastIndex(isDone) : hands.acts > 0;
    if (owed) once('restart', () => { startServices(computer); computer.starts += 1; computer.startedAgain ||= hasTurnedBack() && isTheOneTried(); });
  };
  const leave = () => {
    const said = last('before_removal', 'undo');
    if (answers.leave || (said?.is === 'did' && said.what === 'before_removal')) return;
    once('before_removal', () => { if (computer.cannot.includes('leave')) throw new Failed('leave'); const queue = queueOf(computer); computer.queues = computer.queues.filter((one) => one !== queue); });
  };
  const comeBackIn = () => { const said = last('before_removal', 'undo'); if (said && (said.what === 'before_removal' || said.is === 'does')) once('undo', () => { const queue = queueOf(computer); if (queue && !computer.queues.includes(queue)) computer.queues.push(queue); }); };
  const fails = (does: () => void) => { try { does(); return false; } catch (error) { if (error instanceof Failed) return true; throw error; } };

  if (rules.closesAtOnce) for (const door of Object.keys(disk)) if (disk[door] === 'open' && !answers.doors.includes(door)) set(door, null);
  /** Whether the version that failed is the one that stands here, and whether it works by now. */
  const hasStayed = () => done.has !== undefined && done.failed === keyOf(done.has);
  const works = () => check(computer, rules) && Object.entries(thingsOf(done.has)).every(([thing, value]) => look(thing) === value);
  if (done.failed && !open && ((done.failed !== keyOf(wanted) && rules.forgetsTheMark) || (hasStayed() && rules.unmarksWhatWorks && works()))) note({ failed: null });
  const failedHere = done.failed === keyOf(wanted);
  if (done.oldest !== '0' && !done.has && !computer.isDataThere && !lines().length && rules.forgetsWithTheData) note({ oldest: '0' });
  /** The oldest version that can still read the data. A version may have touched it as soon as it is in place. */
  const oldest = rules.keepsTheOldest ? [done.oldest, ...actsOn().map(({ thing, to }) => (thing === 'current' && to && VERSIONS[to].backTo) || '0')].sort().at(-1)! : '0';
  /** Until its turn, after a failure, and when the map names what cannot read the data, it is held against what it has or has begun. */
  const isHeld = wanted !== null && open?.to !== keyOf(wanted) && (failedHere || !computer.turn || wanted.version < oldest);
  /** The way back ends when the map names something else, and it is this computer's turn for that. */
  const isGoingBack = rules.staysOnTheWayBack && hasTurnedBack();
  if (isGoingBack && (isHeld || open!.to === keyOf(wanted) || !rules.leavesTheWayBack)) return goBack();
  if (isHeld && !rules.holdsWhatItHas) return;
  const wish: Wish | undefined = !isHeld ? wanted : open ? JSON.parse(open.to) : done.has;
  if (wish === undefined || (wish && VERSIONS[wish.version].needs)) return;

  const stays: Things = { ...thingsOf(wish), ...(isHeld && !open && hasStayed() && rules.holdsThingByThing && done.stands) };
  /** What is not Loading Dock's any more gets back what stood there before it came. */
  const before = (): Things => ({ ...atTheStart(), ...done.before });
  const aim: Things = Object.fromEntries(Object.entries({ ...before(), ...stays }).filter(([thing]) => kindOf(thing) !== 'folder'));
  /** Whether somebody else put there what stands there now. */
  const isNotOurs = (thing: string) => {
    const line = actsOn().findLast((one) => one.thing === thing);
    const ours = line ? [line.was, line.to] : thing in done.before ? [done.stands[thing] ?? null] : [];
    return look(thing) !== null && !ours.includes(look(thing));
  };
  const waits = (thing: string) => look(thing) !== aim[thing] && (kindOf(thing) === 'door' && aim[thing] === 'open' ? !answers.doors.includes(thing) : isNotOurs(thing) && answerFor(thing) === undefined);
  if (rules.asksBeforeItBegins && Object.keys(aim).some(waits)) return;
  const folders = Object.keys(disk).filter((thing) => kindOf(thing) === 'folder');
  const folder = wish && `folder ${wish.version}`;
  if (!open && Object.keys(aim).every((thing) => look(thing) === aim[thing]) && (wish ? look(folder!) : !folders.length)) return;

  const fetch = () => {
    if (!folder || !fails(() => set(folder, 'ours'))) return true;
    if (computer.cannot.includes('sum') && !isHeld) note({ failed: keyOf(wanted) });
    return false;
  };
  if (rules.fetchesFirst && !fetch()) return;
  if (open?.to !== keyOf(wish)) hands.act({ is: 'open', to: keyOf(wish), passed: open && rules.keepsPassedBefore ? open.passed : check(computer, rules) });
  const passed = rules.keepsPassedBefore ? lines().findLast((line) => line.is === 'open')!.passed : check(computer, rules);
  const isLeaving = look('unit receiver') !== null && !wish?.queue;
  if (isLeaving && rules.leavesFirst && fails(leave)) return;
  const failed = fails(() => { setAll(aim, stays); if (!rules.fetchesFirst && !fetch()) throw new Failed('folder'); });
  if (isLeaving && !rules.leavesFirst && fails(leave)) return;
  const used = [...done.used, ...actsOn().flatMap(({ by }) => by ?? [])];
  if (!wish) {
    if (failed) return;
    for (const one of folders) set(one, null);
    return note({ has: undefined, failed: null, ...whatStands((thing) => look(thing) !== aim[thing]), oldest, used });
  }
  if (wish.queue) comeBackIn();
  const { step, backTo } = VERSIONS[wish.version];
  if ((failed || !check(computer, rules)) && passed && !step && (!backTo || (done.has && done.has.version >= backTo))) {
    hands.act({ is: 'going back' });
    return goBack();
  }
  if (failed) return;
  note({ has: wish, failed: isHeld ? done.failed : rules.marksWhatStays && !step && !check(computer, rules) ? keyOf(wish) : null, ...whatStands((thing) => thing in stays), oldest: [oldest, backTo ?? '0'].sort().at(-1)!, used });

  /** What stands there now of Loading Dock's, and what stood there before it came. */
  function whatStands(isOurs: (thing: string) => boolean) {
    const ours = Object.entries(before()).filter(([thing]) => kindOf(thing) !== 'folder' && isOurs(thing));
    return { before: Object.fromEntries(ours), stands: Object.fromEntries(ours.map(([thing]) => [thing, look(thing)])) };
  }

  function goBack() {
    const aimed = Object.fromEntries(Object.entries(atTheStart()).filter(([thing]) => kindOf(thing) !== 'folder'));
    if (fails(() => setAll(aimed, thingsOf(done.has)))) return;
    comeBackIn();
    const isItsFault = check(computer, rules) || !rules.checksTheOldOneToo;
    const tried = lines().findLast((line) => line.is === 'open')!.to;
    note({ failed: isItsFault && rules.marksWhatFailed ? tried : null });
  }
}

const ROUNDS = 8;
/** Rounds until one has nothing to do. Returns the acts of the last one. */
function settle(computer: Computer, wish: Wish, rules: Rules = RULES, trouble?: Hands['trouble']): number {
  let acts = 0;
  for (let turn = 0; turn < ROUNDS; turn += 1) { const hands = new Hands(computer); hands.trouble = trouble; round(computer, wish, hands, rules); acts = hands.acts; if (!acts) break; }
  return acts;
}

const empty = (more: Partial<Computer> = {}): Computer => ({ disk: {}, runs: {}, queues: [], network: true, record: [], turn: true, answers: { doors: ['door 4600', 'door 4700', 'door bad'], replace: [], leave: false }, cannot: [], isPluginLeft: false, startedAgain: false, starts: 0, unsound: false, data: '0', isDataThere: false, spoiled: false, ...more });
const works: Brick = { version: '1', port: 4600 };
const role: Brick = { ...works, queue: 'attic' };
const standing = (wish: Wish = works, more: Partial<Computer> = {}) => { const computer = empty(); if (wish?.queue) computer.queues.push(wish.queue); settle(computer, wish); return Object.assign(computer, more, { starts: 0 }); };
const then = (computer: Computer, wish: Wish, more: Partial<Computer> = {}) => { settle(computer, wish); return Object.assign(computer, more); };
const without = (computer: Computer, ...things: string[]) => { for (const thing of things) delete computer.disk[thing]; startServices(computer); return computer; };
const BY_HAND = JSON.stringify({ port: 4600, mine: 'a line of hers' });
const changed = (computer = standing()) => { computer.disk.settings = BY_HAND; return computer; };
const yesTo = (thing: string, value: string) => ({ ...empty().answers, replace: [{ thing, value, at: 1 }] });
const theirs = () => empty({ disk: { command: 'theirs' }, answers: yesTo('command', 'theirs') });
const oneDoor = { ...empty().answers, doors: ['door 4600'] };

type Walk = { from: () => Computer; to: Wish[]; ends: Partial<ReturnType<typeof seen>>; trouble?: Partial<Computer>; calm?: Partial<Computer> };
const gone = { current: null, word: false, queues: [], folders: [], doors: [], units: [], plugin: null, settings: null };
const old = { current: '1', word: true, doors: ['door 4600'], plugin: '1' };
const WALKS: Record<string, Walk> = {
  'a first setup': { from: empty, to: [works], ends: old },
  'a first setup that fails': { from: empty, to: [{ ...works, version: '3' }], ends: { current: '3', word: false, failed: true } },
  'a newer version that works': { from: standing, to: [{ ...works, version: '2' }], ends: { current: '2', word: true, plugin: '2' } },
  'a newer version that fails': { from: standing, to: [{ ...works, version: '3' }], ends: { ...old, failed: true } },
  'a newer version that fails and has no way back': { from: standing, to: [{ ...works, version: '4' }], ends: { current: '4', word: false, failed: true } },
  'a newer version that waits for a step': { from: standing, to: [{ ...works, version: '5' }], ends: { current: '5', word: false, failed: false } },
  'a version that has worked for months is broken by something else': { from: () => standing(works, { network: false }), to: [works], ends: { current: '1', word: false, failed: false } },
  'a newer version that lacks a value': { from: standing, to: [{ ...works, version: '6' }], ends: old },
  'an older version that cannot read the data': { from: () => standing({ ...works, version: '7' }), to: [works], ends: { current: '7', word: true } },
  'an older version that cannot read what a brick left behind': { from: () => then(standing({ ...works, version: '7' }), null), to: [works], ends: { current: null } },
  'an older version, once the data that it could not read is deleted for good': { from: () => then(standing({ ...works, version: '7' }), null, { data: '0', isDataThere: false }), to: [works], ends: old },
  'a changed value that works': { from: standing, to: [{ ...works, port: 4700 }], ends: { ...old, doors: ['door 4700'] } },
  'a changed value that fails': { from: standing, to: [{ ...works, port: 'bad' }], ends: { ...old, failed: true } },
  'the map names a third version meanwhile': { from: standing, to: [{ ...works, version: '2' }, { ...works, version: '3', port: 4700 }], ends: { word: true, failed: true, current: '2', plugin: '2' } },
  'the map takes a bad version back meanwhile': { from: standing, to: [{ ...works, version: '3' }, works], ends: { ...old, failed: false } },
  'what failed is wanted again after the map said something else': { from: () => then(standing(works, { cannot: ['door 4700'] }), { ...works, port: 4700 }, { cannot: [] }), to: [works, { ...works, port: 4700 }], ends: { word: true, doors: ['door 4700'] } },
  'a role goes': { from: () => standing(role), to: [works], ends: { ...old, queues: [] } },
  'a role goes with a version that fails': { from: () => standing(role), to: [{ ...works, version: '3' }], ends: { ...old, queues: ['attic'], failed: true } },
  'a role goes and is wanted again meanwhile': { from: () => standing(role), to: [works, role], ends: { current: '1' } },
  'the network goes away during the change': { from: standing, to: [{ ...works, version: '2' }], trouble: { network: false }, calm: { network: true }, ends: { current: '2', word: true, failed: false } },
  'the network goes away during the change, and does not come back': { from: standing, to: [{ ...works, version: '2' }], trouble: { network: false }, ends: { current: '2', word: false, failed: true, restless: false } },
  "another installer's program is taken over": { from: theirs, to: [works], ends: { ...old, command: 'ours' } },
  "another installer's program is taken over by a version that fails": { from: theirs, to: [{ ...works, version: '3' }], ends: { current: null, word: true, command: 'theirs', failed: true } },
  "another installer's program, and nobody has answered": { from: () => ({ ...theirs(), answers: empty().answers }), to: [works], ends: { current: null, word: true, command: 'theirs' } },
  'the brick goes': { from: () => standing(role), to: [null], ends: gone },
  'the brick goes, and what it took over comes back': { from: () => then(theirs(), works), to: [null], ends: { current: null, word: true, command: 'theirs' } },
  'the brick goes in the middle of a bad update': { from: standing, to: [{ ...works, version: '3' }, null], ends: { current: null, folders: [] } },
  'the brick goes, and a newer one is wanted meanwhile': { from: standing, to: [null, { ...works, version: '2' }], ends: { current: '2', word: true } },
  'the brick goes, and is wanted without its role meanwhile': { from: () => standing(role), to: [null, works], ends: { ...old, queues: [] } },
  'an update, and meanwhile the brick goes': { from: standing, to: [{ ...works, version: '2' }, null], ends: gone },
  'a first setup, and meanwhile the brick goes': { from: empty, to: [works, null], ends: gone },
  'a role comes, and meanwhile the brick goes': { from: standing, to: [role, null], ends: gone },
  'a role goes with a version that fails, and meanwhile the brick goes': { from: () => standing(role), to: [{ ...works, version: '3' }, null], ends: gone },
  "another installer's program is taken over, and meanwhile the brick goes": { from: theirs, to: [works, null], ends: { ...gone, word: true, command: 'theirs' } },
  "another installer's program is taken over by a version that fails, and meanwhile the brick goes": { from: theirs, to: [{ ...works, version: '3' }, null], ends: { ...gone, word: true, command: 'theirs' } },
  'a value that fails, and meanwhile one that works': { from: standing, to: [{ ...works, port: 'bad' }, { ...works, port: 4700 }], ends: { ...old, doors: ['door 4700'] } },
  'a version without a way back, and meanwhile the old one is wanted again': { from: standing, to: [{ ...works, version: '4' }, works], ends: { current: '4', word: false } },
  'the brick goes, and is wanted again meanwhile': { from: () => standing(role), to: [null, role], ends: { current: '1' } },
  'a file changed by hand, and nobody has answered': { from: changed, to: [{ ...works, version: '2' }], ends: { current: '1', settings: BY_HAND } },
  'a file changed by hand, and the answer is to replace it': { from: () => Object.assign(changed(), { answers: yesTo('settings', BY_HAND) }), to: [{ ...works, version: '2' }], ends: { current: '2', word: true } },
  'the same change by hand comes back after its answer was used': { from: () => changed(then(Object.assign(changed(), { answers: yesTo('settings', BY_HAND) }), works)), to: [works], ends: { settings: BY_HAND } },
  'a new door, and nobody has answered': { from: () => standing(works, { answers: oneDoor }), to: [{ ...works, version: '2', port: 4700 }], ends: { ...old, failed: false } },
  'the answer for a door is taken back': { from: () => standing(works, { answers: { ...oneDoor, doors: [] } }), to: [works], ends: { current: '1', doors: [] } },
  'a download that breaks off for a while': { from: () => standing(works, { cannot: ['folder'] }), to: [{ ...works, version: '2' }], calm: { cannot: [] }, ends: { current: '2', word: true } },
  'a download that never comes': { from: () => standing(works, { cannot: ['folder'] }), to: [{ ...works, version: '2' }], ends: { ...old, failed: false } },
  'files with a wrong sum': { from: () => standing(works, { cannot: ['folder', 'sum'] }), to: [{ ...works, version: '2' }], ends: { ...old, failed: true } },
  'a door that cannot be opened': { from: () => standing(works, { cannot: ['door 4700'] }), to: [{ ...works, port: 4700 }], ends: { ...old, failed: true } },
  'no door can be opened for a while, not even the old one': { from: standing, to: [{ ...works, version: '2', port: 4700 }], trouble: { cannot: ['door'] }, calm: { cannot: [] }, ends: { ...old, failed: true, restless: false } },
  'the old door cannot be opened again, and the map names a version that works': { from: standing, to: [{ version: '3', port: 4700 }, { version: '2', port: 4700 }], trouble: { cannot: ['door 4600'] }, ends: { current: '2', word: true, doors: ['door 4700'], plugin: '2' } },
  'the old door cannot be opened again, and the brick goes': { from: standing, to: [{ version: '3', port: 4700 }, null], trouble: { cannot: ['door 4600'] }, ends: gone },
  'on the way back the map names another version, and it is not the turn of this computer': { from: standing, to: [{ version: '3', port: 4700 }, { version: '2', port: 4700 }], trouble: { cannot: ['door'] }, calm: { cannot: [], turn: false }, ends: old },
  'an agent program takes no plugin for a while': { from: () => standing(works, { cannot: ['plugin'] }), to: [{ ...works, version: '2' }], calm: { cannot: [] }, ends: { current: '2', word: true, plugin: '2', failed: false } },
  'an agent program takes no plugin while a version fails': { from: () => standing(works, { cannot: ['plugin'] }), to: [{ ...works, version: '3' }], calm: { cannot: [] }, ends: { ...old, failed: true } },
  'an agent program takes the plugin again while the computer waits for its turn': { from: () => then(standing(works, { cannot: ['plugin'] }), { ...works, version: '2' }, { cannot: [], turn: false }), to: [{ ...works, version: '7' }], ends: { current: '2', word: true, plugin: '2', failed: false } },
  'a newer version whose plugin has an error': { from: standing, to: [{ ...works, version: '8' }], ends: { ...old, failed: true } },
  'an agent program takes no plugin for a while, and then finds an error in it': { from: () => standing(works, { cannot: ['plugin'] }), to: [{ ...works, version: '8' }], calm: { cannot: [] }, ends: { current: '8', plugin: '1', failed: true, restless: false } },
  'a first setup whose plugin has an error': { from: empty, to: [{ ...works, version: '8' }], ends: { current: '8', word: false, failed: true, restless: false } },
  'an agent program does not give the plugin back while the brick goes': { from: () => standing(works, { cannot: ['plugin'] }), to: [null], calm: { cannot: [] }, ends: gone },
  'a first setup whose door cannot be opened for a while': { from: () => empty({ cannot: ['door'] }), to: [works], calm: { cannot: [] }, ends: old },
  'a first setup whose door can never be opened': { from: () => empty({ cannot: ['door'] }), to: [works], ends: { current: '1', doors: [], word: false, failed: true } },
  'the old door can never be opened again': { from: standing, to: [{ version: '3', port: 4700 }], trouble: { cannot: ['door 4600'] }, ends: { current: '1', doors: [], word: false, failed: true, restless: false } },
  'the command before a removal fails': { from: () => standing(role, { cannot: ['leave'] }), to: [null], ends: { ...old, queues: ['attic'] } },
  'the command before a removal fails, and the answer is to go on': { from: () => standing(role, { cannot: ['leave'], answers: { ...empty().answers, leave: true } }), to: [null], ends: { current: null, folders: [] } },
  'a service and its door vanish while the computer waits for its turn': { from: () => without(standing(works, { turn: false }), 'unit service', 'door 4600'), to: [{ ...works, version: '2' }], ends: old },
  'a service and its door vanish after a version has failed': { from: () => without(then(standing(), { ...works, version: '3' }), 'unit service', 'door 4600'), to: [{ ...works, version: '3' }], ends: { ...old, failed: true } },
};

const names = (things: Things, first: string) => Object.keys(things).filter((thing) => kindOf(thing) === first).sort();
/** All that somebody could notice. A folder that no version needs is a matter of tidying, as long as the brick stands. */
function seen(computer: Computer, wish: Wish) {
  const { disk, runs, queues, unsound, spoiled, starts, record } = computer;
  /** What the look names as failed: also a change that a round could not finish. */
  const [done, open] = [record.findLast((line) => line.is === 'done'), record.findLast((line) => line.is === 'open')];
  const failed = open?.to ?? done?.failed;
  return { current: disk.current ?? null, settings: disk.settings ?? null, command: disk.command ?? null, plugin: disk.plugin ?? null, doors: names(disk, 'door'), units: names(disk, 'unit'), runs, queues, folders: wish ? names(disk, 'folder').filter((folder) => folder === `folder ${disk.current}`) : names(disk, 'folder'), word: check(computer), failed: wish !== null && failed === keyOf(wish), unsound, spoiled, startedAgain: computer.startedAgain, restless: starts > 6 };
}

/** Follows a walk with the cuts it is given, one for each start of the program, and then without any. */
function follow({ from, to, trouble, calm }: Walk, cuts: readonly { at: number; kind: Kind }[], rules: Rules) {
  const computer = structuredClone(from());
  let ticks = 0;
  const waiting = [...cuts];
  const change = (what?: Partial<Computer>) => { Object.assign(computer, structuredClone(what ?? {})); };
  const comes = () => change(trouble);
  const wasCut = () => {
    const cut = waiting.shift();
    const hands = new Hands(computer, cut?.at, cut?.kind);
    hands.trouble = comes;
    try { round(computer, to[0], hands, rules); } catch (error) { if (!(error instanceof Cut)) throw error; return true; }
    ticks = hands.ticks;
    return false;
  };
  while (wasCut() && waiting.length);
  // The next state of the map is there before the program starts again. Without a cut the first one is done by then.
  if (!cuts.length || to.length === 1) settle(computer, to[0], rules, comes);
  change(calm);
  const wish = to.at(-1)!;
  const again = settle(computer, wish, rules);
  return { ticks, again, seen: seen(computer, wish) };
}

function* cutsOf(ticks: number, twice: boolean) {
  for (const kind of ['killed', 'power'] as const) for (let at = 1; at <= ticks; at += 1) {
    yield [{ at, kind }];
    if (twice) for (const second of ['killed', 'power'] as const) for (let next = 1; next <= ticks; next += 1) yield [{ at, kind }, { at: next, kind: second }];
  }
}

const endsAsThePageSays = ({ ends }: Walk, { again, seen: end }: ReturnType<typeof follow>) => {
  assert.deepEqual(Object.fromEntries(Object.keys(ends).map((key) => [key, end[key as keyof typeof end]])), ends);
  assert.equal(again, 0, 'a second run does nothing');
  assert.equal(end.unsound, false, 'nothing stood without what it stands on');
  assert.equal(end.startedAgain, false, 'what had failed was not started once more');
  assert.equal(end.spoiled, false, 'no version was started on data that it cannot read');
};
/** How many cuts of a walk end otherwise than without a cut. When the map changes meanwhile, the first change may have ended before or never begun. */
function wrongEnds(walk: Walk, twice: boolean, rules: Rules = RULES) {
  const whole = follow(walk, [], RULES);
  const right = [whole, follow({ ...walk, to: walk.to.slice(-1) }, [], RULES)].map(({ seen: end }) => JSON.stringify([end, 0]));
  let [all, wrong] = [0, 0];
  for (const cuts of cutsOf(whole.ticks, twice)) {
    all += 1;
    const cut = follow(walk, cuts, rules);
    if (!right.includes(JSON.stringify([cut.seen, cut.again]))) wrong += 1;
  }
  return { all, wrong };
}

for (const [name, walk] of Object.entries(WALKS)) {
  test(`${name}: every cut ends as without the cut`, (t) => {
    endsAsThePageSays(walk, follow(walk, [], RULES));
    const [once, twice] = [wrongEnds(walk, false), wrongEnds(walk, true)];
    t.diagnostic(`${once.all} single cuts and ${twice.all - once.all} pairs of cuts, ${twice.wrong} end otherwise`);
    assert.equal(twice.wrong, 0);
  });
}

/** What each rule is for: one walk that ends wrongly without it, among others. */
const NEEDED: Record<keyof Rules, string> = {
  keepsPassedBefore: 'a newer version that fails',
  owesARestart: 'a changed value that works',
  saysWhenDone: 'a newer version that works',
  marksWhatFailed: 'a changed value that fails',
  forgetsTheMark: 'what failed is wanted again after the map said something else',
  checksTheOldOneToo: 'the network goes away during the change',
  staysOnTheWayBack: 'no door can be opened for a while, not even the old one',
  leavesFirst: 'a role goes',
  goesBackwards: 'the brick goes',
  asksBeforeItBegins: 'a new door, and nobody has answered',
  usesAnAnswerOnce: 'the same change by hand comes back after its answer was used',
  closesAtOnce: 'the answer for a door is taken back',
  holdsWhatItHas: 'a service and its door vanish after a version has failed',
  keepsTheOldest: 'an older version that cannot read the data',
  fetchesFirst: 'a download that never comes',
  leavesTheWayBack: 'the old door cannot be opened again, and the map names a version that works',
  pluginStopsNothing: 'an agent program takes no plugin for a while',
  readsThePluginsErrors: 'a newer version whose plugin has an error',
  marksWhatStays: 'a newer version that fails and has no way back',
  unmarksWhatWorks: 'the network goes away during the change',
  holdsThingByThing: 'an agent program takes no plugin for a while, and then finds an error in it',
  forgetsWithTheData: 'an older version, once the data that it could not read is deleted for good',
};
for (const [rule, name] of Object.entries(NEEDED)) {
  test(`without "${rule}", "${name}" ends otherwise`, () => {
    const rules = { ...RULES, [rule]: false };
    const isWrong = () => { try { endsAsThePageSays(WALKS[name], follow(WALKS[name], [], rules)); return false; } catch (error) { if (error instanceof assert.AssertionError) return true; throw error; } };
    assert.ok(isWrong() || wrongEnds(WALKS[name], true, rules).wrong > 0);
  });
}
