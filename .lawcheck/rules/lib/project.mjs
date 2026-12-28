// What the rules have to know of this project: its types, its places and the order of its parts.

/** The types of law.yaml that a rule asks for by name. Lawcheck stops a rule that asks for a type the law does not have. */
export const TYPES = {
  composition: 'composition',
  port: 'port',
  adapters: ['adapter', 'adapter-of-time-and-chance'],
  simulatedSide: 'simulated-side',
  contract: 'contract',
  manifest: 'manifest',
  clientLook: 'client-look',
  simulator: 'simulator',
  /** These are invented from end to end, so nothing of the computer they run on may get in. */
  readsNoEnvironment: ['simulated-side', 'invented-thing', 'invented-brick', 'world', 'simulator', 'simulator-program'],
};

/** Where the four sides of a port lie. A place that ends with a slash is a folder. */
export const PLACES = {
  port: 'src/<part>/ports/<port>.ts',
  real: 'src/<part>/adapters/<port>/',
  simulated: 'sim/ports/<part>/<port>.ts',
  contract: 'test/contracts/<part>/<port>.test.ts',
};

/** The parts of the program. Each may use only those that stand before it, and `shared`. */
export const PARTS = ['map', 'manifests', 'operations', 'checks', 'rules', 'work', 'tidying', 'watch'];

/** The one file that makes the word "works" out of answers. */
export const VERDICT = 'src/shared/words/verdict.ts';
/** The one file that says why a plan waits for a yes, and the four reasons in its words. */
const YES = 'src/work/domain/needs-a-yes.ts';
export const DECIDED = { works: VERDICT, 'goes for good': YES, costs: YES, 'a new door': YES, 'only you can choose': YES };
/** What an adapter answers when it could not find out. */
export const COULD_NOT = 'could not ask';
/** The one file that starts a program, and the one that writes, replaces or deletes a file. */
export const PROGRAMS = 'src/careful/programs.ts';
export const FILES = 'src/careful/files.ts';
