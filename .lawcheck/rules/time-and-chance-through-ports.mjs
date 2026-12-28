// A deadline of a request, AbortSignal.timeout, is no reading of the clock and stays allowed in an adapter.
import { timeIn } from './lib/time.mjs';

export async function check({ files: [file] }) {
  return (await timeIn(file))
    .map(({ line, kind, what }) => ({ line, message: kind === 'zone' ? `${what}, so it goes by the computer it runs on; the person's zone comes from the port clock, hand it on by name` : `${what}; ask the port clock or chance` }));
}
