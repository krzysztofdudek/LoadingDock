// A manifest reaches every computer that takes it, and nobody asks there. So it names its files by what cannot change.
const OPERATIONS = ['files', 'settings', 'services', 'commands', 'plugin', 'doors', 'steps', 'leftovers'];
const PART = [...OPERATIONS.filter((name) => name !== 'files'), 'needs', 'check', 'order', 'before_removal', 'stays'];
const TOP = ['form', 'title', 'files', 'programs', 'values', 'back_to', 'asks_first', 'everywhere', 'roles'];
const COMMIT = /^(?!0{40})[0-9a-f]{40}$/;
const SUM = /^(?!0{63})[0-9a-f]{64}$/;
const NPM = /^sha512-[A-Za-z0-9+/]{86}==$/;
const DAY = /^\d{4}-\d\d-\d\d(T[\d:.]+Z)?$/;

export function check({ files: [file] }) {
  const lineOf = (word) => Math.max(1, file.lines.findIndex((line) => line.includes(`"${word}"`)) + 1);
  let says;
  try { says = JSON.parse(file.text); } catch (error) { return [{ line: 1, message: `is no JSON: ${error.message}` }]; }
  const out = [];
  const say = (word, message) => out.push({ line: lineOf(word), message });
  const only = (of, known, where) => { for (const name of Object.keys(of ?? {})) if (!known.includes(name)) say(name, `has "${name}" ${where}, which Loading Dock does not know; what fits no operation is a step`); };
  only(says, TOP, 'at the top');
  only(says.asks_first, ['costs', 'loses'], 'under asks_first');
  const parts = [says.everywhere, ...Object.values(says.roles ?? {})].filter(Boolean);
  for (const part of parts) only(part, PART, 'in a part');
  for (const [port, { stranger }] of parts.flatMap(({ doors }) => Object.entries(doors ?? {}))) if (stranger !== 'nothing' && !Object.keys(stranger ?? {}).length) say(port, 'opens a door and does not say what a stranger gets there, so nobody can try it');
  const goes = parts.flatMap(({ leftovers }) => leftovers?.goes ?? []);
  for (const kept of parts.flatMap(({ leftovers }) => Object.keys(leftovers?.asks ?? {}))) if (goes.some((folder) => `${kept}/`.startsWith(`${folder.replace(/\/$/, '')}/`))) say(kept, `keeps ${kept} under asks, and it lies in a folder under goes`);
  const { git, commit, npm, sum, before, archive, sums, ...rest } = says.files ?? {};
  only(rest, [], 'under files');
  if (git && !COMMIT.test(commit)) say('files', 'names no commit; a branch or a tag may hold other files tomorrow, so write all 40 characters of it');
  if (npm && !NPM.test(sum)) say('files', 'names no sum for the package of npm; npm view <package>@<version> dist.integrity prints it');
  if (npm && !DAY.test(before)) say('files', 'does not say before which day the packages of others were taken; without it each computer gets what is newest there');
  if (archive && !(Object.keys(sums ?? {}).length && Object.values(sums).every((one) => SUM.test(one)))) say('files', 'names no sum for each archive; write the sha256 of each');
  if (says.programs && !(git || npm || archive)) say('programs', 'has programs and says nowhere where they come from');
  return out;
}
