// Real addresses that this repository may name. Each one lets something through, so the person who owns the project decides on it.
const KNOWN_PLACES = [
  'docker.io', 'dl.google.com', // packages that plugins bring
  'github.com', // the project itself, and the public tools that plugins bring
  'claude.ai', 'chatgpt.com', 'antigravity.google', 'x.ai', 'gh.io', 't3.codes', 'nodejs.org', // where the makers give out what plugins set up
  'tailscale.com', 'login.tailscale.com', // the private network
  'agent-plugins.org', // the form of plugin.json
];

// Reserved for examples: the names below, with the private network that nobody has, 192.0.2.*, 198.51.100.*, 203.0.113.* and +1 XXX 555 01XX.
const NAMES = /(^|\.)(example\.(com|net|org|ts\.net)|example|test|invalid|localhost)$/i;
const NUMBERS = /^(127\.0\.0\.1|0\.0\.0\.0|\[::1\]|192\.0\.2\.\d+|198\.51\.100\.\d+|203\.0\.113\.\d+)$/;
/** Whole ranges that a public standard or Tailscale's own pages name, for a firewall. No single address in them. */
const RANGES = /(?<![\w.:/])(?:100\.64\.0\.0\/10|10\.0\.0\.0\/8|172\.16\.0\.0\/12|192\.168\.0\.0\/16|169\.254\.0\.0\/16|fc00::\/7|fe80::\/10|fd7a:115c:a1e0::\/48)(?![\w.\/])/g;
const PLACES = [
  /\b[a-z][a-z\d+.-]*:\/\/(?:[^\s'"`/@]*@)?(\[[^\]]+\]|[\w.-]*\w)/gi,
  /[\w.+-]+@([\w-]+(?:\.[\w-]+)*\.[a-z][\w-]*)/gi,
  /(?<![\w@.\/-])((?:[\w-]+\.)+(?:com|net|org|eu|cloud|dev|io))(?![\w-])/gi,
  /(?<![\d./])(\d{1,3}(?:\.\d{1,3}){3})(?![\d.])/g,
];
const SECRET = /BEGIN (?:[A-Z\d]+ )*PRIVATE KEY-|\b(?:gh[pousr]_|github_pat_|glpat-)[\w-]{20,}/;
const PHONE = /\+\d[\d ()-]{7,}\d/g;
/** The folder of one name under `/Users/` or `/home/` is somebody's, also on a mounted disk. */
const DISK = /(?<![\w.~:/-])(?:\/[\w.-]+)*\/(?:Users|home)\/(?!Shared\b)[a-z][\w.-]*/i;
/** Polish letters, and words of every day that English does not have. */
const POLISH = /[ąćęłńśźżĄĆĘŁŃŚŹŻ]|(?<![\w'-])(nie|sie|oraz|przez|tylko|zeby|ktory|ktora|ktore|trzeba|moze|kiedy|wszystkie|jezeli)(?![\w'-])/i;

export function check({ files: [file] }) {
  const out = [];
  file.lines.forEach((line, index) => {
    const text = line.replace(RANGES, '');
    const add = (message) => out.push({ line: index + 1, message });
    const real = (what) => add(`${what} could be real; use what is reserved for examples, such as example.com, +1 202 555 0143 or ~/Workspace`);
    for (const pattern of PLACES) for (const [whole, place] of text.matchAll(pattern)) if (!NAMES.test(place) && !NUMBERS.test(place) && !KNOWN_PLACES.includes(place)) real(whole);
    for (const [number] of text.matchAll(PHONE)) if (!/^\+1\d{3}55501\d\d$/.test(number.replace(/[ ()-]/g, ''))) real(number);
    if (SECRET.test(text)) add('holds a private key or a token; not even one made for a test stands here. Make it while the test runs');
    const [folder] = DISK.exec(text) ?? [];
    if (folder) real(folder);
    const [word] = POLISH.exec(text) ?? [];
    if (word) add(`"${word}" is Polish; everything in this repository is in English`);
  });
  return out;
}
