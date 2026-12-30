In plain words: an agent types `lease cpu --system any -- <a heavy command>`, and such commands take turns. Alone on a card
it needs nothing more: each computer then has a line of its own, opens nothing and starts nothing by itself.

**Several computers with one queue.** One keeps it: always on, and reached by all others in the private network. In the set
they share stand `queue_on`, `address` and `port`; what one computer gives stands on its own card. Ask the person before: a
job typed on one computer brings its code to another and can do there whatever the account can. Set up the one that keeps the
queue first, then the others, one after another. A newer version goes the same way. On a client's computer write only
`address` and `port` on its own card, and no `group` that names the person's others.

**Keys.** Each computer has one of its own, the same on it and on the computer that keeps the queue. For that one itself `up`
makes it. For each other one `check` prints this line. After the person's yes to let that computer in, type it where you sit.
KEEPER and COMPUTER are what you type after ssh, and NAME is the name on the card. For the computer where you sit, `sh -c`
stands in place of `ssh` and its word. The key goes through the line and is not shown. Never print one, and never put one
into a file, a card or an answer.

```sh
ssh KEEPER 'cd ~/.oma/engine-room/config && if test -e "keys/NAME"; then echo "The queue has a key of NAME already"; false; fi' && ssh COMPUTER 'cd ~/.oma/engine-room/config && umask 077 && if test -e key; then echo "NAME has a key already" >&2; false; else head -c 32 /dev/urandom > key.new && cat key.new; fi' | ssh KEEPER 'cd ~/.oma/engine-room/config && umask 077 && mkdir -p keys && cat > "keys/.NAME" && if test $(wc -c < "keys/.NAME") -eq 32; then mv "keys/.NAME" "keys/NAME"; else rm -f "keys/.NAME"; false; fi' && ssh COMPUTER 'cd ~/.oma/engine-room/config && mv key.new key'
```

It never writes over a key. `lease check --json`, typed where the queue is, lists under `computers` whom the queue has a key of
and whether it can use it. When one side has it already, or the two are not the same, ask the person whether that computer
is still to be let in. Then delete `~/.oma/engine-room/config/key` there and `~/.oma/engine-room/config/keys/NAME` where the
queue is, and type the line. A computer that left the queue and comes back needs that too, because the queue has dropped its
side.

**Another address on a client's computer.** Its card names no `queue_on`, so nobody can tell whether the queue moved or this
is another one, and it does not leave the old queue by itself. `up` waits. Ask the person. For another queue type `lease
leave` on that computer. For the same one write the new address under `server` in its
`~/.oma/engine-room/config/computer.json`. Then `up`.

**The cards of the areas** are the person's, and nothing here writes them. Work leaves the computer where it was typed only
when its card says both whose code it is and where it may run, such as `"recognise": { "repositories":
["example.org/marta/*"] }` and `"heavy_on": ["Attic"]`, and that card lies on both computers. `rented` lets it onto a rented
computer, and `stays` names what never leaves. A computer by itself needs none of it. Propose the words, and let the person
decide.

**Whose job it is.** A program of the person that prints who types a job can stand on the card, as `"more":
{ "who": ["~/bin/who-types"] }`, from Engine Room 0.7.0 on. `lease` asks it when neither `--as` nor `LEASE_WHO` says a name. A list
of words, the first a whole path. The program itself is the person's, and nothing here lays it.

**Large programs of the person's own,** such as a local model that they start themselves, can stand there too:
`"more": { "own_programs": [{ "program": "python3.12", "with": ["main.py"], "memory_gb": 30 }] }`. While one runs outside of a job,
the queue keeps that memory for it. `with` names whole arguments that must all be there. Only for a computer with Engine
Room 0.7.1 or later: 0.7.0 passes over `with`.

**Only the person types** `lease rent`, its limits and its key, and `lease guard on`. Renting costs money, and the guard stops
heavy commands typed without `lease`. Nothing on a card switches them on, and what is on stays on.

**One that stands already** is taken over with its settings, keys, queue, record, open jobs and renting. The same version
does not start anew, an older one is renewed, and a newer one waits until the card names it. Its sum: `curl -fsSL <the
address that check names> | shasum -a 256`. What another tool laid beside it, `plan` names. A service or a command `lease`
of that tool goes after a yes to its sign; stop that tool first, or it comes back. When the installer fails after the yes,
the service is laid back and runs again. One that keeps the queue with an older version than the card names gets no sign,
because nothing would lead back: whoever laid it brings Engine Room to that version first, then `up` again. When that tool
is gone, write the version that stands there on the card with its sum, `up` with the sign that `plan` shows then, and raise
the card after that. One with a newer version than the card names waits until the card names it. A queue that `up` finds
running without a service that names it is started by a script: `systemctl --user status <its process>` on Linux, or its
parents in `ps`, tell which. A hook of it the person takes out.

**Back to an older version:** write that version and its sum on the cards, and `up` the computers in the same order. Read the
changelog of Engine Room before: where it says that the older one cannot read the state of the queue, do not go back. Never
put an old copy of that state back, or jobs run twice.

**Off** waits as long as a job runs or waits. A computer leaves the queue by itself. The one that keeps the queue goes last,
when no other has a key there. For one that is gone for good, type `lease leave "<its name>"` where the queue is. When it was
cut off, `up` again goes on with it, and so it does after the card names engine-room again. Keys and settings that were not
from the card stay in `~/.oma/engine-room/config`, the record in `data`, and the next `up` finds them. Limits of renting go
with the queue. Ask before you delete any of it.
