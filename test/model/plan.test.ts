// What a yes counts for, and what the wall leaves out (docs/architecture.md, part 3), on invented plans and cards.
// It proves the rules and not the program, and it uses nothing of the program.
import assert from 'node:assert/strict';
import test from 'node:test';

/** `asks` says what waits for a yes there, and `answers` what may be said. `isInFiles` marks what comes from an edit in `~/Map` that nobody has saved. */
type Item = { computer: string; brick: string; does: string; asks?: string; answers?: string[]; at?: string; isInFiles?: true };
/** All agents on a computer share its `~/Map`. `saved` counts what others have saved on the git host. */
type Desk = { items: Item[]; saved: number; asleep: string[]; done: string[] };
/** What the last line of a plan holds. */
type Typed = { files?: string; yes?: string; letters?: Record<string, string> };

const RULES = { savesOnlyWhatWasShown: true, keepsTheMarksApart: true, asksNoMarkForNothing: true, countsWhatWaits: true, countsOnlyWhatWaits: true, countsNoTimes: true, leavesWhatWaits: true, wallIsForThoseWithoutTheMap: true, looksForClientsOnly: true, looksForNames: true, givesHerOwnTheWholeList: true, givesAClientNothingOfIt: true, printsNoneOfIt: true };
type Rules = typeof RULES;

const LETTERS = 'ABCDEFGH';
const keyOf = ({ computer, brick, does, asks }: Item) => [computer, brick, does, asks].join(' | ');
/** What waits, in an order that does not hang on who added it, with a letter where there is something to choose. */
function whatWaits({ items }: Desk) {
  let letters = 0;
  return items.filter(({ asks }) => asks).toSorted((a, b) => (keyOf(a) < keyOf(b) ? -1 : 1)).map((item) => ({ item, letter: item.answers && LETTERS[letters++] }));
}
/** The program prints four characters of each sum. This one is over the files of `~/Map`, and there is none when nothing in them waits to be saved. */
function markOfFiles({ items, saved }: Desk) {
  const edits = items.filter(({ isInFiles }) => isInFiles).map(keyOf).sort();
  return edits.length ? JSON.stringify([edits, saved]) : undefined;
}
/** And this one over what waits for the yes. */
function markOf(desk: Desk, rules: Rules) {
  const waits = whatWaits(desk).map(({ item, letter }) => [letter, keyOf(item), rules.countsNoTimes ? undefined : item.at]);
  return JSON.stringify([rules.countsWhatWaits && waits, rules.countsOnlyWhatWaits ? undefined : [desk.items.map(keyOf), desk.asleep], rules.keepsTheMarksApart ? undefined : markOfFiles(desk)]);
}
const plan = (desk: Desk, rules: Rules): Typed => ({ files: markOfFiles(desk), yes: markOf(desk, rules) });
function act(desk: Desk, { files, yes, letters = {} }: Typed, rules: Rules) {
  const now = markOfFiles(desk);
  /** A mark counts only while there is something for it. */
  const isAsked = (something: boolean) => something || !rules.asksNoMarkForNothing;
  if (rules.savesOnlyWhatWasShown && isAsked(now !== undefined) && files !== now) return 'other files';
  if (yes && isAsked(whatWaits(desk).length > 0) && yes !== markOf(desk, rules)) return 'something else waits';
  const waits = whatWaits(desk);
  for (const item of desk.items) {
    const letter = waits.find((one) => one.item === item)?.letter;
    const isAnswered = yes && (!item.answers || item.answers.includes(letters[letter!]));
    delete item.isInFiles;
    if (!item.asks || isAnswered || !rules.leavesWhatWaits) desk.done.push(letter ? `${item.does}: ${letters[letter]}` : item.does);
  }
  desk.items = desk.items.filter(({ does }) => !desk.done.some((one) => one.startsWith(does)));
  return 'done';
}

const door = (port: number): Item => ({ computer: 'Attic', brick: 'front-desk', does: `opens door ${port}`, asks: 'a new door' });
const file = (computer: string, sum: string, at = '9 March, 21:14'): Item => ({ computer, brick: 'front-desk', does: `file on ${computer}`, asks: sum, answers: ['replace', 'keep'], at });
const newer = { computer: 'Desk', brick: 'lawcheck', does: 'lawcheck 0.2.1' };
const desk = (...items: Item[]): Desk => ({ items: structuredClone(items), saved: 0, asleep: [], done: [] });
const edited = (item: Item): Item => ({ ...item, isInFiles: true });
/** What another agent on the same computer has written into the map, and is still asking about. */
const theirs = () => edited({ computer: 'Booth', brick: 'front-desk', does: 'front-desk leaves Booth' });

/** Marta sees a plan, something happens, and her yes to that plan comes. When only the files differ, the agent makes the plan again and types its line with her yes. */
function yesAfter(meanwhile: (desk: Desk) => void, rules: Rules, letters: Record<string, string> = { A: 'replace' }) {
  const at = desk(edited(door(4600)), file('Loft', '9f2c'), edited(newer));
  const shown = plan(at, rules);
  meanwhile(at);
  const first = act(at, { ...shown, letters }, rules);
  if (first !== 'other files') return { ends: [first], done: at.done };
  return { ends: [first, act(at, { files: plan(at, rules).files, yes: shown.yes, letters }, rules)], done: at.done };
}
const ALL = ['opens door 4600', 'file on Loft: replace', 'lawcheck 0.2.1'];

/** The cards and values of docs/design.md, with one client more. */
const AREAS = [
  { name: 'Own work', kind: 'own', words: ['quill'], repositories: ['git.example.com/marta/*'] },
  { name: 'Tallow Street Radio', kind: 'client', words: ['tallow'], repositories: ['git.example.org/tallow/*'] },
  { name: 'Dapple Quay Puppets', kind: 'client', words: [], repositories: ['git.example.org/dapple/*'] },
];
const COMPUTERS = {
  Attic: { worksFor: ['Own work'], holdsTheMap: true }, Loft: { worksFor: ['Own work'], holdsTheMap: false },
  Booth: { worksFor: ['Tallow Street Radio'], holdsTheMap: false }, Shelf: { worksFor: ['Own work', 'Tallow Street Radio'], holdsTheMap: false },
};
function whatArrives(name: keyof typeof COMPUTERS, lines: string[], rules: Rules) {
  const { worksFor, holdsTheMap } = COMPUTERS[name];
  if (holdsTheMap && rules.wallIsForThoseWithoutTheMap) return lines;
  const names = AREAS.filter((area) => !worksFor.includes(area.name) && (area.kind === 'client' || !rules.looksForClientsOnly))
    .flatMap((area) => [...(rules.looksForNames ? [area.name] : []), ...area.words, ...area.repositories.map((one) => one.replace('*', ''))]);
  return lines.filter((line) => !names.some((one) => line.toLowerCase().includes(one.toLowerCase())));
}

/** The list for the guards is the one value that the wall knows by its name. */
const PRIVATE_WORDS = ['attic.example', 'Tallow Street Radio', 'dapple'];
const worksForAClient = (name: keyof typeof COMPUTERS) => AREAS.some(({ name: area, kind }) => kind === 'client' && COMPUTERS[name].worksFor.includes(area));
function privateWordsOn(name: keyof typeof COMPUTERS, words: string[], rules: Rules) {
  if (worksForAClient(name) && rules.givesAClientNothingOfIt) return [];
  return rules.givesHerOwnTheWholeList && !worksForAClient(name) ? words : whatArrives(name, words, rules);
}
/** What a plan says of a value that differs, in the map or in a file that somebody changed by hand. */
const saysOf = (value: string, was: unknown, is: unknown, rules: Rules) => value === 'private_words' && rules.printsNoneOfIt ? `another value for: ${value}` : `${value}: ${was} -> ${is}`;

const WALKS: Record<string, (rules: Rules) => void> = {
  'the yes comes, and nothing has happened': (rules) => assert.deepEqual(yesAfter(() => {}, rules), { ends: ['done'], done: ALL }),
  'a computer has gone to sleep since': (rules) => assert.deepEqual(yesAfter((at) => { at.asleep.push('Desk'); }, rules), { ends: ['done'], done: ALL }),
  'another agent has saved something since': (rules) => assert.deepEqual(yesAfter((at) => { at.saved += 1; }, rules), { ends: ['other files', 'done'], done: ALL }),
  'another agent takes a brick away in the same files': (rules) => assert.deepEqual(yesAfter((at) => { at.items.push(theirs()); }, rules), { ends: ['other files', 'done'], done: [...ALL, theirs().does] }),
  'nobody has seen what another agent has written': (rules) => {
    const at = desk(edited(newer)); const shown = plan(at, rules);
    at.items.push(theirs());
    for (const typed of [shown, {}]) assert.equal(act(at, typed, rules), 'other files');
    assert.deepEqual(at.done, []);
  },
  'the same line is typed twice': (rules) => {
    const at = desk(edited(newer), file('Loft', '9f2c')); const typed = { ...plan(at, rules), letters: { A: 'replace' } };
    assert.deepEqual([act(at, typed, rules), act(at, typed, rules)], ['done', 'done']);
    assert.deepEqual(at.done, [ALL[2], ALL[1]]);
  },
  'the file was looked at once more, and it is the same': (rules) => assert.deepEqual(yesAfter((at) => { at.items[1].at = '10 March, 08:00'; }, rules), { ends: ['done'], done: ALL }),
  'another agent adds a door': (rules) => assert.deepEqual(yesAfter((at) => { at.items.push(edited(door(4700))); }, rules), { ends: ['other files', 'something else waits'], done: [] }),
  'the letter would mean another file': (rules) => assert.deepEqual(yesAfter((at) => { at.items.unshift(file('Desk', '77aa')); }, rules), { ends: ['something else waits'], done: [] }),
  'the file is changed once more': (rules) => assert.deepEqual(yesAfter((at) => { at.items[1].asks = '0b1d'; }, rules), { ends: ['something else waits'], done: [] }),
  'a letter is not answered': (rules) => assert.deepEqual(yesAfter(() => {}, rules, {}), { ends: ['done'], done: [ALL[0], ALL[2]] }),
  'nobody has said yes': (rules) => { const at = desk(edited(door(4600)), edited(newer)); assert.equal(act(at, { files: plan(at, rules).files }, rules), 'done'); assert.deepEqual(at.done, [newer.does]); },
  'the desk has to know its clients': (rules) => { const values = ['areas: Own work, Tallow Street Radio', 'Booth: Tallow Street Radio, key 5b0e']; assert.deepEqual(whatArrives('Attic', values, rules), values); },
  "a client's computer has to know the desk": (rules) => { const values = ["desk: Marta Quill's desk", 'page: https://attic.example.ts.net:4600', 'On my own work, ask me first.']; assert.deepEqual(whatArrives('Booth', values, rules), values); },
  'a client stays off the computers of others': (rules) => {
    assert.deepEqual(whatArrives('Loft', ['Mend the tallow player first.', 'Ask before you delete.'], rules), ['Ask before you delete.']);
    assert.deepEqual(whatArrives('Booth', ['tallow comes first', 'Dapple Quay Puppets pays by the hour.', 'see git.example.org/dapple/cut'], rules), ['tallow comes first']);
  },
  'her own computers know every private word, and a client none': (rules) => {
    for (const name of ['Attic', 'Loft'] as const) assert.deepEqual(privateWordsOn(name, PRIVATE_WORDS, rules), PRIVATE_WORDS);
    for (const name of ['Booth', 'Shelf'] as const) assert.deepEqual(privateWordsOn(name, PRIVATE_WORDS, rules), []);
  },
  'the list changes, and the plan shows no word of it': (rules) => {
    const said = [saysOf('private_words', PRIVATE_WORDS, [...PRIVATE_WORDS, 'thistle'], rules), saysOf('port', 4600, 4700, rules)];
    assert.ok(![...PRIVATE_WORDS, 'thistle'].some((word) => said.join().includes(word)));
    assert.deepEqual(said, ['another value for: private_words', 'port: 4600 -> 4700']);
  },
};
for (const [name, walk] of Object.entries(WALKS)) test(name, () => walk(RULES));

/** What each rule is for: one walk that ends wrongly without it, among others. */
const NEEDED: Record<keyof Rules, string> = {
  savesOnlyWhatWasShown: 'nobody has seen what another agent has written',
  keepsTheMarksApart: 'another agent takes a brick away in the same files',
  asksNoMarkForNothing: 'the same line is typed twice',
  countsWhatWaits: 'another agent adds a door',
  countsOnlyWhatWaits: 'a computer has gone to sleep since',
  countsNoTimes: 'the file was looked at once more, and it is the same',
  leavesWhatWaits: 'nobody has said yes',
  wallIsForThoseWithoutTheMap: 'the desk has to know its clients',
  looksForClientsOnly: "a client's computer has to know the desk",
  looksForNames: 'a client stays off the computers of others',
  givesHerOwnTheWholeList: 'her own computers know every private word, and a client none',
  givesAClientNothingOfIt: 'her own computers know every private word, and a client none',
  printsNoneOfIt: 'the list changes, and the plan shows no word of it',
};
for (const [rule, name] of Object.entries(NEEDED)) test(`without "${rule}", "${name}" ends otherwise`, () => assert.throws(() => WALKS[name]({ ...RULES, [rule]: false }), assert.AssertionError));
