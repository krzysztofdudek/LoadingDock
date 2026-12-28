import { child, sourcesOf, textIn, walk } from './tree.mjs';

const TIMERS = new Set(['setTimeout', 'setInterval', 'setImmediate', 'Atomics']);
const CHANCE = new Set(['randomUUID', 'randomBytes', 'randomInt', 'getRandomValues']);
const KEYS = new Set(['generateKeyPair', 'generateKeyPairSync', 'generateKey', 'generateKeySync']);
/** These go by the time zone of the computer on which they run. */
const LOCAL = /^([gs]et(Hours|Minutes|Date|Day|Month|FullYear)|getTimezoneOffset|to(Date|Time)String)$/;
/** These do too, unless they are told which zone. */
const SHOWS = /(^|\.)(DateTimeFormat|toLocale(Date|Time)?String)$/;
const NAMED = new Set(['identifier', 'property_identifier', 'shorthand_property_identifier', 'shorthand_property_identifier_pattern']);
/** What each may do without reading the clock or rolling a die. */
const RECKONS = { Date: (name) => ['parse', 'UTC'].includes(name), Math: (name) => name !== 'random', Temporal: (name) => name !== 'Now' };

/** Whether `Date`, `Math` or `Temporal` is read here, rolled, or passed on under another name. Reckoning with it is fine. */
function reads(node, parent, text) {
  if (parent?.type === 'member_expression' && node.field === 'object') return !RECKONS[text(node)](text(child(parent, 'property')));
  if (/type_identifier|type_annotation/.test(parent?.type)) return false;
  if (text(node) !== 'Date') return true;
  if (parent?.type === 'new_expression') return !child(parent, 'arguments')?.children.some((one) => one.named);
  return parent?.type !== 'binary_expression';
}

/** Whether a call shows a time, or makes one out of its parts, in the zone of the computer. */
function isLocal(node, text) {
  const [called, given] = [text(child(node, 'function') ?? child(node, 'constructor')), child(node, 'arguments')];
  return SHOWS.test(called) ? !/\btimeZone\b/.test(text(given)) : called === 'Date' && (given?.children.filter((one) => one.named).length ?? 0) > 1;
}

/** Every place of a file that starts a timer, reads the clock or its time zone, rolls a die or makes a key: { line, kind, what }. */
export async function timeIn(file) {
  const { root } = await file.tree();
  const text = textIn(file);
  const out = new Map();
  const say = (line, kind, what) => out.set(line, { line, kind, what });
  for (const { line, name } of await sourcesOf(file)) if (name && /^(node:)?timers(\/promises)?$/.test(name)) say(line, 'timer', `imports ${name}`);
  for (const { node, parent } of walk(root)) {
    if (['call_expression', 'new_expression'].includes(node.type) && isLocal(node, text)) say(node.line, 'zone', `calls ${text(child(node, 'function') ?? child(node, 'constructor')).slice(-40)} without a time zone`);
    if (!NAMED.has(node.type)) continue;
    const name = text(node);
    // A socket has a `setTimeout` of its own. The machine's comes alone or from `self`.
    const owner = parent?.type === 'member_expression' && node.field === 'property' ? text(child(parent, 'object')) : undefined;
    if (TIMERS.has(name) && (node.type !== 'property_identifier' || owner === 'self' || parent?.type === 'pair_pattern')) say(node.line, 'timer', `uses ${name}`);
    else if (CHANCE.has(name)) say(node.line, 'chance', `uses ${name}`);
    else if (KEYS.has(name)) say(node.line, 'key', `makes a key with ${name}`);
    else if (name === 'hrtime') say(node.line, 'clock', 'uses hrtime');
    // The port may have a word of its own for it. The machine's comes from `node:os` or `process`.
    else if (name === 'uptime' && (parent?.type === 'import_specifier' || ['os', 'process'].includes(owner))) say(node.line, 'clock', 'uses uptime');
    else if (owner !== undefined && LOCAL.test(name)) say(node.line, 'zone', `uses ${name}`);
    else if (node.type !== 'identifier') continue;
    else if (name === 'performance' && parent?.type === 'member_expression') say(node.line, 'clock', 'uses performance');
    else if (Object.hasOwn(RECKONS, name) && reads(node, parent, text)) say(node.line, name === 'Math' ? 'chance' : 'clock', `reads ${text(parent).split('\n')[0].slice(0, 40)}`);
    // The machine as one object hides which of its names is taken.
    else if (['globalThis', 'global'].includes(name) || (name === 'self' && parent?.type === 'subscript_expression')) say(node.line, 'clock', `takes something from ${name}`);
  }
  return [...out.values()];
}
