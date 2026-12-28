// Whose turn it is, and which state of the map counts (docs/architecture.md, parts 4 and 6), followed on four invented computers.
// It proves the rules and not the program, and it uses nothing of the program.
import assert from 'node:assert/strict';
import test from 'node:test';

/** Desk and Loft are laptops. Booth and Attic never sleep. Desk and Attic hold the map, the other two are given their part of it. */
const NAMES = ['Desk', 'Loft', 'Booth', 'Attic'] as const;
type Name = (typeof NAMES)[number];
const LAPTOPS: Name[] = ['Desk', 'Loft'];
const isHolder = (name: Name) => name === 'Desk' || name === 'Attic';
const PARTS = NAMES.filter((name) => !isHolder(name));

type State = { version: number; isDoorOpen: boolean };
/** `failed` is the version that a change brought and that did not pass its check: it goes back, or it stays until it works. */
type Look = { version: number; word: 'works' | 'waits' | 'broken'; failed: number | null; lacksAnAnswer: boolean };
/** `from` is the state of the map that it was made from. */
type Part = State & { from: number };
/** `goesBackTo` is there as long as the way back is not finished. */
type Computer = { isAwake: boolean; runs: State; failed: number | null; goesBackTo?: number; from: number; tried: number[]; went: State[] };
type World = {
  /** The computers that the map names, those that lack an answer for what it wants now, those where an agent program takes no plugin, and those that cannot finish a way back. */
  names: Name[]; asks: Name[]; takesNoPlugin: Name[]; cannotGoBack: Name[];
  /** Every state the map ever had, and the one that the git host has now. */
  map: State[]; host: number;
  parts: Record<string, Part>; looks: Record<Name, Look>; computers: Record<Name, Computer>;
  isBad: (version: number, name: Name, world: World) => boolean;
  hasNoWayBack: (version: number) => boolean;
  waits: (world: World, name: Name) => boolean;
  /** Computers that were let begin a version whose failure somebody had told of already. */
  letInLate: Name[];
};

const RULES = { onlyForward: true, namesTheMap: true, isRefusedWhenBehind: true, failureHoldsUp: true, countsWhatStays: true, countsWhatGoesBack: true, failsOnlyAtAChange: true, countsOnlyTheMap: true, pluginIsNoFailure: true, waitingIsEnough: true, goesPastTheSleeping: true, goesPastTheAsking: true, closesAtOnce: true };
type Rules = typeof RULES;

const each = <T>(value: (name: Name) => T) => Object.fromEntries(NAMES.map((name) => [name, value(name)])) as Record<Name, T>;
function world({ start = { version: 1, isDoorOpen: false }, isBad = () => false, hasNoWayBack = () => false, waits = () => false }: { start?: State } & Partial<Pick<World, 'isBad' | 'hasNoWayBack' | 'waits'>> = {}): World {
  return {
    names: [...NAMES], asks: [], takesNoPlugin: [], cannotGoBack: [], map: [start], host: 0, isBad, hasNoWayBack, waits, letInLate: [],
    parts: Object.fromEntries(PARTS.map((name) => [name, { ...start, from: 0 }])),
    looks: each(() => ({ version: start.version, word: 'works', failed: null, lacksAnAnswer: false })),
    computers: each(() => ({ isAwake: true, runs: start, failed: null, from: 0, tried: [], went: [start] })),
  };
}
const say = (all: World, state: State) => { all.map.push(state); all.host = all.map.length - 1; };
const passes = (all: World, name: Name) => { const { version } = all.computers[name].runs; return !version || !all.isBad(version, name, all); };
const wordOf = (all: World, name: Name) => !passes(all, name) || all.takesNoPlugin.includes(name) ? 'broken' : all.waits(all, name) || all.asks.includes(name) ? 'waits' : 'works';
/** Whether a look tells of a failure of this version, on a computer that the map still names. */
const hasFailed = ({ looks, names }: World, version: number, rules: Rules) => NAMES.some((name) => looks[name].failed === version && (!rules.countsOnlyTheMap || names.includes(name)));

function isItsTurn(all: World, name: Name, version: number, rules: Rules) {
  const { looks, computers, names } = all;
  if (rules.failureHoldsUp && hasFailed(all, version, rules)) return false;
  return names.slice(0, names.indexOf(name)).every((before) => (rules.goesPastTheSleeping && !computers[before].isAwake) || (rules.goesPastTheAsking && looks[before].lacksAnAnswer)
    || (looks[before].version === version && (rules.waitingIsEnough || looks[before].word === 'works')));
}
/** Until its turn a computer keeps its version. A door closes at once. */
function whatItGets(all: World, name: Name, has: State, wanted: State, rules: Rules): State {
  if (has.version === wanted.version || isItsTurn(all, name, wanted.version, rules)) {
    if (has.version !== wanted.version && hasFailed(all, wanted.version, RULES)) all.letInLate.push(name);
    return wanted;
  }
  return { version: has.version, isDoorOpen: rules.closesAtOnce ? has.isDoorOpen && wanted.isDoorOpen : has.isDoorOpen };
}

/** One round. Wherever it yields, another computer may go on, and the lid may close. */
function* round(all: World, name: Name, rules: Rules): Generator<undefined, void> {
  const me = all.computers[name];
  const sees = isHolder(name) ? all.host : all.parts[name].from;
  if (sees >= me.from || !rules.onlyForward) me.from = sees;
  const state = isHolder(name) ? all.map[me.from] : all.parts[name];
  yield;
  if (me.goesBackTo && !all.cannotGoBack.includes(name)) { me.runs = { ...me.runs, version: me.goesBackTo }; delete me.goesBackTo; }
  const old = me.runs;
  const { version, isDoorOpen } = all.asks.includes(name) ? old : isHolder(name) ? whatItGets(all, name, old, state, rules) : state;
  if (isDoorOpen !== old.isDoorOpen || (version !== old.version && version !== me.failed)) {
    if (version !== old.version && version !== me.failed) me.tried.push(version);
    me.runs = { version: version === me.failed ? old.version : version, isDoorOpen };
    me.went.push(me.runs);
    yield;
    if (me.runs.version !== old.version) {
      me.failed = !passes(all, name) || (!rules.pluginIsNoFailure && all.takesNoPlugin.includes(name)) ? version : null;
      if (me.failed && old.version && !all.hasNoWayBack(version)) {
        if (all.cannotGoBack.includes(name)) me.goesBackTo = old.version;
        else { me.runs = { version: old.version, isDoorOpen }; me.went.push(me.runs); }
      }
    }
  }
  yield;
  const stays = me.failed === me.runs.version;
  if (stays && passes(all, name)) me.failed = null;
  const isNamed = me.goesBackTo ? rules.countsWhatGoesBack : !stays || rules.countsWhatStays;
  const isBrokenLater = !rules.failsOnlyAtAChange && !passes(all, name) && !all.waits(all, name);
  all.looks[name] = { version: me.goesBackTo ?? me.runs.version, word: wordOf(all, name), failed: isBrokenLater ? me.runs.version : isNamed ? me.failed : null, lacksAnAnswer: all.asks.includes(name) };
  if (!isHolder(name)) return;
  for (const other of PARTS) {
    const had = all.parts[other];
    const next: Part = { ...whatItGets(all, other, had, all.map[me.from], rules), from: me.from };
    const isNew = next.version !== had.version || next.isDoorOpen !== had.isDoorOpen || (rules.namesTheMap && next.from !== had.from);
    if (!isNew || (rules.onlyForward && had.from > me.from)) continue;
    yield;
    // The git host refuses a push from somebody who has not seen what is there. The next round tries again.
    if (all.parts[other] === had || !rules.isRefusedWhenBehind) all.parts[other] = next;
  }
}
const whole = (all: World, name: Name, rules: Rules) => { for (const _ of round(all, name, rules)); };
const settle = (all: World, rules: Rules, rounds = 12) => { for (let count = 0; count < rounds; count += 1) for (const name of NAMES) if (all.computers[name].isAwake) whole(all, name, rules); };
/** A computer that has nothing yet takes the place of another, or comes anew. */
const setUpAnew = (all: World, name: Name) => {
  const nothing = { version: 0, isDoorOpen: false };
  all.computers[name] = { isAwake: true, runs: nothing, failed: null, from: 0, tried: [], went: [nothing] };
  all.looks[name] = { version: 0, word: 'broken', failed: null, lacksAnAnswer: false };
  if (!isHolder(name)) all.parts[name] = { ...nothing, from: all.parts[name].from };
};
const versions = (all: World) => NAMES.map((name) => all.computers[name].runs.version).join(' ');
const triedBy = (all: World, version: number) => NAMES.filter((name) => all.computers[name].tried.includes(version)).join(' ');

const TWO: State = { version: 2, isDoorOpen: false };
const OPEN: State = { version: 1, isDoorOpen: true };
const SHUT: State = { version: 1, isDoorOpen: false };

const WALKS: Record<string, (rules: Rules) => void> = {
  'a new version reaches one computer after the other': (rules) => {
    const all = world(); say(all, TWO);
    whole(all, 'Desk', rules);
    assert.equal(versions(all), '2 1 1 1');
    settle(all, rules);
    assert.equal(versions(all), '2 2 2 2');
  },
  'a laptop sleeps, and the others do not wait for it': (rules) => {
    const all = world(); all.computers.Desk.isAwake = false; say(all, TWO); settle(all, rules);
    assert.equal(versions(all), '1 2 2 2');
    all.computers.Desk.isAwake = true; settle(all, rules);
    assert.equal(versions(all), '2 2 2 2');
  },
  'something on the first computer waits for the person': (rules) => {
    const all = world({ waits: ({ computers }, name) => name === 'Desk' && computers.Desk.runs.version === 2 }); say(all, TWO); settle(all, rules);
    assert.equal(versions(all), '2 2 2 2');
  },
  'an answer is missing on one computer': (rules) => {
    const all = world(); all.asks = ['Desk']; say(all, TWO); settle(all, rules);
    assert.equal(versions(all), '1 2 2 2');
    all.asks = []; settle(all, rules);
    assert.equal(versions(all), '2 2 2 2');
  },
  'a version without a way back breaks, and then the lids close': (rules) => {
    const all = world({ isBad: (version) => version === 2, hasNoWayBack: (version) => version === 2 }); say(all, TWO); settle(all, rules);
    for (const lid of LAPTOPS) { all.computers[lid].isAwake = false; settle(all, rules); }
    assert.equal(versions(all), '2 1 1 1');
  },
  'what stayed broken is mended there, and the others go on': (rules) => {
    let isMended = false;
    const all = world({ isBad: (version, name) => version === 2 && name === 'Desk' && !isMended, hasNoWayBack: () => true }); say(all, TWO); settle(all, rules);
    assert.equal(versions(all), '2 1 1 1');
    isMended = true; settle(all, rules);
    assert.equal(versions(all), '2 2 2 2');
  },
  'the way back does not end on the first computer, and its lid closes': (rules) => {
    const all = world({ isBad: (version) => version === 2 }); all.cannotGoBack = ['Desk']; say(all, TWO); settle(all, rules);
    all.computers.Desk.isAwake = false; settle(all, rules);
    assert.equal(triedBy(all, 2), 'Desk');
    all.computers.Desk.isAwake = true; all.cannotGoBack = []; settle(all, rules);
    assert.equal(versions(all), '1 1 1 1');
  },
  'the computer that all others need is replaced by an empty one': (rules) => {
    const all = world({ isBad: (_, name, { computers }) => name !== 'Attic' && !computers.Attic.runs.version }); settle(all, rules);
    setUpAnew(all, 'Attic'); for (const name of ['Desk', 'Loft', 'Booth'] as const) whole(all, name, rules);
    settle(all, rules);
    assert.equal(versions(all), '1 1 1 1');
    assert.ok(NAMES.every((name) => all.looks[name].word === 'works'));
  },
  'what has worked for months breaks on one computer, and a new one comes': (rules) => {
    let isKeyThere = true;
    const all = world({ isBad: (_, name) => name === 'Desk' && !isKeyThere }); settle(all, rules);
    isKeyThere = false; settle(all, rules); setUpAnew(all, 'Loft'); settle(all, rules);
    assert.equal(versions(all), '1 1 1 1');
    assert.equal(all.looks.Desk.word, 'broken');
  },
  'the computer on which a version failed is lost': (rules) => {
    const all = world({ isBad: (version, name) => version === 2 && name === 'Desk' }); say(all, TWO); settle(all, rules);
    all.computers.Desk.isAwake = false; settle(all, rules);
    assert.equal(versions(all), '1 1 1 1');
    all.names = ['Loft', 'Booth', 'Attic']; settle(all, rules);
    assert.equal(versions(all), '1 2 2 2');
  },
  'an agent program takes no plugin on the first computer': (rules) => {
    const all = world(); all.takesNoPlugin = ['Desk']; say(all, TWO); settle(all, rules);
    assert.equal(versions(all), '2 2 2 2');
    assert.equal(all.looks.Desk.word, 'broken');
  },
  'a first setup whose step on every computer needs the last one': (rules) => {
    const all = world({ start: { version: 0, isDoorOpen: false }, waits: ({ computers }, name) => name !== 'Attic' && computers.Attic.runs.version !== 1 });
    say(all, SHUT); settle(all, rules);
    assert.equal(versions(all), '1 1 1 1');
    assert.ok(NAMES.every((name) => all.looks[name].word === 'works'));
  },
  'a version fails on the laptops, and then their lids close': (rules) => {
    const all = world({ isBad: (version) => version === 2 }); say(all, TWO); settle(all, rules);
    for (const lid of LAPTOPS) { all.computers[lid].isAwake = false; settle(all, rules); }
    assert.equal(triedBy(all, 2), 'Desk');
    assert.equal(versions(all), '1 1 1 1');
  },
  'a version that failed is followed by one that works': (rules) => {
    const all = world({ isBad: (version) => version === 2 }); say(all, TWO); settle(all, rules); say(all, { ...TWO, version: 3 }); settle(all, rules);
    assert.equal(versions(all), '3 3 3 3');
  },
  'a holder is still in the middle of an old round': (rules) => {
    const all = world(); const slow = round(all, 'Desk', rules); slow.next();
    say(all, TWO); all.looks.Desk = { ...all.looks.Desk, version: 2 };
    whole(all, 'Attic', rules); whole(all, 'Loft', rules);
    for (const _ of slow);
    whole(all, 'Loft', rules); settle(all, rules);
    assert.deepEqual(all.computers.Loft.went.map(({ version }) => version), [1, 2]);
  },
  'the git host has an older map than before': (rules) => {
    const all = world(); say(all, TWO); settle(all, rules); all.host = 0; settle(all, rules);
    assert.equal(versions(all), '2 2 2 2');
  },
  'a door is closed again before a slow holder has opened it': (rules) => {
    const all = world(); say(all, OPEN);
    const slow = round(all, 'Desk', rules); slow.next();
    say(all, SHUT); whole(all, 'Attic', rules);
    for (const _ of slow);
    whole(all, 'Booth', rules);
    assert.ok(all.computers.Booth.went.every(({ isDoorOpen }) => !isDoorOpen));
  },
  'two holders write the same part at once': (rules) => {
    const all = world(); say(all, OPEN);
    // The fourth stop is right before it writes the first part.
    const slow = round(all, 'Desk', rules); for (let stop = 0; stop < 4; stop += 1) slow.next();
    say(all, SHUT); whole(all, 'Attic', rules); whole(all, 'Loft', rules);
    for (const _ of slow);
    whole(all, 'Loft', rules);
    assert.ok(all.computers.Loft.went.every(({ isDoorOpen }) => !isDoorOpen));
  },
  'a door is closed while a computer waits for its turn': (rules) => {
    const all = world({ start: OPEN, isBad: (version) => version === 2 }); say(all, TWO); settle(all, rules);
    assert.ok(NAMES.every((name) => !all.computers[name].runs.isDoorOpen));
    assert.equal(versions(all), '1 1 1 1');
  },
  'evenings by chance': (rules) => {
    let seed = 7;
    const chance = (upTo: number) => { seed = (seed * 1103515245 + 12345) % 2147483648; return Math.floor((seed / 2147483648) * upTo); };
    for (let evening = 0; evening < 20000; evening += 1) {
      const isBad = chance(2) === 0;
      const hasNoWayBack = chance(2) === 0;
      const all = world({ isBad: (version) => isBad && version === 2, hasNoWayBack: () => hasNoWayBack });
      if (chance(4) === 0) all.asks = [LAPTOPS[chance(2)]];
      if (chance(4) === 0) all.cannotGoBack = [LAPTOPS[chance(2)]];
      const going: Partial<Record<Name, Generator<undefined, void>>> = {};
      const says = [OPEN, TWO];
      for (let move = 0; move < 70; move += 1) {
        if (says.length && move > 5 && chance(8) === 0) say(all, says.shift()!);
        if (chance(12) === 0) { const lid = all.computers[LAPTOPS[chance(2)]]; lid.isAwake = !lid.isAwake; }
        const name = NAMES[chance(4)];
        if (!all.computers[name].isAwake) continue;
        going[name] ??= round(all, name, rules);
        if (going[name].next().done) delete going[name];
      }
      all.asks = []; all.cannotGoBack = [];
      for (const state of says) say(all, state);
      for (const name of NAMES) all.computers[name].isAwake = true;
      for (const name of NAMES) for (const _ of going[name] ?? []);
      settle(all, rules);
      const { computers } = all;
      assert.deepEqual(all.letInLate, [], 'nobody begins what has failed elsewhere');
      assert.ok(NAMES.every((name) => !computers[name].runs.isDoorOpen), 'the door is closed in the end');
      assert.ok(NAMES.every((name) => computers[name].went.filter(({ isDoorOpen }, at) => isDoorOpen && !computers[name].went[at - 1]?.isDoorOpen).length < 2), 'and nobody opens it twice');
      if (!isBad) assert.equal(versions(all), '2 2 2 2');
      if (isBad && !hasNoWayBack) assert.equal(versions(all), '1 1 1 1');
      assert.ok(!isBad || !computers.Attic.tried.length, 'what breaks never reaches the last computer');
      assert.ok(isBad || NAMES.every((name) => computers[name].tried.join() === '2'), 'a good version is begun once and stays');
    }
  },
};
for (const [name, walk] of Object.entries(WALKS)) test(name, () => walk(RULES));

/** What each rule is for: one walk that ends wrongly without it, among others. */
const NEEDED: Record<keyof Rules, string> = {
  onlyForward: 'the git host has an older map than before',
  namesTheMap: 'a door is closed again before a slow holder has opened it',
  isRefusedWhenBehind: 'two holders write the same part at once',
  failureHoldsUp: 'a version fails on the laptops, and then their lids close',
  countsWhatStays: 'a version without a way back breaks, and then the lids close',
  countsWhatGoesBack: 'the way back does not end on the first computer, and its lid closes',
  failsOnlyAtAChange: 'the computer that all others need is replaced by an empty one',
  countsOnlyTheMap: 'the computer on which a version failed is lost',
  pluginIsNoFailure: 'an agent program takes no plugin on the first computer',
  goesPastTheAsking: 'an answer is missing on one computer',
  waitingIsEnough: 'a first setup whose step on every computer needs the last one',
  goesPastTheSleeping: 'a laptop sleeps, and the others do not wait for it',
  closesAtOnce: 'a door is closed while a computer waits for its turn',
};
for (const [rule, name] of Object.entries(NEEDED)) test(`without "${rule}", "${name}" ends otherwise`, () => assert.throws(() => WALKS[name]({ ...RULES, [rule]: false }), assert.AssertionError));
