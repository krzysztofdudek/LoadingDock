import { FOREIGN_NAMES, KNOWN_PLACES } from './lib/allowed.mjs';
import { TYPES } from './lib/project.mjs';

// Reserved for examples: the names below, with the private network that nobody has, 192.0.2.*, 198.51.100.*, 203.0.113.* and +1 XXX 555 01XX.
const NAMES = /(^|\.)(example\.(com|net|org|ts\.net)|example|test|invalid|localhost)$/i;
const NUMBERS = /^(127\.0\.0\.1|0\.0\.0\.0|\[::1\]|192\.0\.2\.\d+|198\.51\.100\.\d+|203\.0\.113\.\d+)$/;
const PATTERNS = [
  /\b[a-z][a-z\d+.-]*:\/\/(?:[^\s'"`/@]*@)?(\[[^\]]+\]|[\w.-]+)/gi,
  /[\w.+-]+@([\w-]+(?:\.[\w-]+)*\.[a-z][\w-]*)/gi,
  /['"`]((?:[\w-]+\.)+(?:com|net|org|eu|cloud|dev|app|io))(?::\d+)?['"`/]/gi,
  // The same without quotes, as in a pasted output of a terminal.
  /(?<![\w@.\/'"`-])((?:[\w-]+\.)+(?:com|net|org|eu|cloud|dev))(?![\w-])/gi,
  /(?<![\d./])(\d{1,3}(?:\.\d{1,3}){3})(?![\d.])/g,
];
const SECRET = /BEGIN (?:[A-Z\d]+ )*PRIVATE KEY|\b(?:gh[pousr]_|github_pat_|glpat-)[\w-]{20,}/;
const PHONE = /\+\d[\d ()-]{7,}\d/g;
/** The folder of one name under `/Users/` or `/home/` is somebody's, also on a mounted disk. `~`, `/Users/Shared` and `/Users/<name>` are nobody's. */
const DISK = /(?:file:\/\/|(?<![\w.~:/-]))(?:\/[\w.-]+)*\/(?:Users|home)\/(?!Shared\b)[a-z][\w.-]*/i;
/** Polish letters, and words of every day that English does not have. A document in another language is for the drawing board too. */
const POLISH = /[ąćęłńśźżĄĆĘŁŃŚŹŻ]|(?<![\w'-])(nie|sie|oraz|przez|tylko|zeby|ktory|ktora|ktore|klocek|klocka|klocki|trzeba|moze|kiedy|wszystkie|jezeli)(?![\w'-])/i;
/** `process.env`, `process['env']`, `import.meta.env`, the module `node:process`, and `process` handed on whole. */
const ENVIRONMENT = /\bprocess\s*(\??\.\s*env\b|\[)|\bimport\.meta\.env\b|(from|import|require)\s*\(?\s*['"](node:)?process['"]|=\s*process\b(?!\s*[.?[(])|[(,]\s*process\s*[),]/;

export function check({ files: [file] }) {
  const out = [];
  const known = Object.keys(FOREIGN_NAMES).filter((name) => FOREIGN_NAMES[name].trim());
  file.lines.forEach((text, index) => {
    const add = (message) => out.push({ line: index + 1, message });
    const say = (what) => add(`${what} could be real; use what is reserved for examples, such as example.com, +1 202 555 0143 or ~/Map`);
    for (const pattern of PATTERNS) for (const [whole, place] of text.matchAll(pattern)) if (!NAMES.test(place) && !NUMBERS.test(place) && !KNOWN_PLACES[place]?.trim()) say(whole);
    for (const [number] of text.matchAll(PHONE)) if (!/^\+1\d{3}55501\d\d$/.test(number.replace(/[ ()-]/g, ''))) say(number);
    if (SECRET.test(text)) add('holds a private key or a token; none stands in this repository, not even one made for a test. Make it while the test runs');
    const [folder] = DISK.exec(text) ?? [];
    if (folder) say(folder);
    const [word] = POLISH.exec(known.reduce((rest, name) => rest.replaceAll(name, ''), text)) ?? [];
    if (word) add(`"${word}" is Polish; everything in this repository is in English, what a person reads too`);
    if (TYPES.readsNoEnvironment.includes(file.type) && ENVIRONMENT.test(text)) add('reads the environment of this computer, where the real keys and addresses are; take the value as an argument');
  });
  return out;
}
