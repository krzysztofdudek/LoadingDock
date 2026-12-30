# A program with an install of its own

Some programs bring `install/up` and `install/off`, and the person may have used them by hand before Loading Dock came. A plugin for such a program runs that install itself, and takes over what it finds: nothing is laid anew, and from then on the program is renewed and taken off with the plugin. `caretaker` and `mail-room` in `../../Plugins` are whole examples.

Take over only what is the same, or what the program's own install put there. What another tool laid or starts is `other`: say in one sentence how to stop it by hand, and wait.

## What stands there already

| | |
|---|---|
| `knows <path>` | what lies there in the plugin's own folder is answered for, so it does not keep the plugin away. With `knows <kind> <place> [key]` a thing stays on the list though no helper lays it this time |
| `stands <kind> <place> [key]` | this is the same as ours would be. `plan` says so, and `up` takes it over |
| `own_program "<what it is called>" <path>…` | whether `$PLACE/program`, with `$PLACE` for `~/.oma/<name>`, holds these paths as `$PROGRAM` has them, now or at an earlier commit. Sets `own_at` to that commit. When it is none, it says so itself |
| `own_since <commit> "<what it is called>" <path>…` | the same for one that was taken over before, at that commit, and that somebody may have installed anew by hand |
| `own_command <path> <mark>` | whether the command there is still the one that the install wrote, by a text that is in it |
| `own_service <service> <its file> <word>` | whether it runs, and its file is as `install/up` writes it between two lines with that word |
| `names_other_node <file>…` | whether one of these files starts a node that is not the one of Loading Dock, so that the install has to run again |
| `past` | sets `PAST` to a git folder with the commits behind what `fetch` brought, to compare with an earlier version |

## What stands in the way

`in_the_way "<sentence>" <kind> <place>` says it. In a look `plan` gets a line `other` with that place, and the script goes on. Else the person gets the sentence, and it fails. `differs "<what>"` behind it adds a line about what is other:

```sh
in_the_way "On $COMPUTER another program holds the tapes. Stop it with tape-old stop, then loading-dock up $COMPUTER" program tape-old || return 1
differs "tape-old runs, and only one of the two can"
```

`yes_to <kind> <place>` says in `up` whether the person has given a sign for what `in_the_way` named so. `yes_to <kind> <place> "<sentence>" <file before> <file after>` is for a change that nothing waits for: `plan` shows the sentence with a sign, and `up` makes the change only when this says yes.

## A file that its program reads at any moment

`one_write <file> <function> <last>` has all that the function sets with `fields` in that JSON file come into it at once. Before that `<last>` gets two files, the one as it would be and the one as it is. It may change more in the first with `fields`, and when it fails nothing is written. In the function `undo left` takes out by then what this version no longer sets. In a look `<last>` gets both files too, as they would be with a yes to everything, so it can say what the change means. `t3-code` shows how.
