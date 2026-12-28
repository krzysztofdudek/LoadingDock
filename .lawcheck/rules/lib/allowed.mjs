// The exceptions of the law. Each one lets something through, so each is a decision of the person who owns the project.

/** Packages without any contact with the outside that the inner code may import. */
export const PURE_PACKAGES = [];

/** What a test of behaviour may import from outside the repository. */
export const TEST_PACKAGES = ['node:test', 'node:assert', 'node:assert/strict'];

/** Words of the simulator's kind that mean something in the product, as 'word': 'what it means here'. */
export const OWN_WORDS = {};

/** Real addresses that this repository may name, as 'host': 'why'. */
export const KNOWN_PLACES = {
  'github.com': 'the documents link to the public tools they name, and manifests take files from there',
  'claude.ai': 'the line of the maker that sets up Claude Code',
  'chatgpt.com': 'the line of the maker that sets up Codex',
  'gh.io': 'the line of the maker that sets up Copilot',
  't3.codes': 'the line of the maker that sets up T3',
  'tailscale.com': 'the line of the maker that sets up the private network',
};

/** Invented names in worlds and tests whose letters would read as Polish, as 'name': 'what it tries'. */
export const FOREIGN_NAMES = { 'Łąka/Zażółć': 'a folder with letters outside English' };
