It guards against a mistake of an agent. Whoever means to get round it can, with the whole path of the real git, so
do not tell the person that it keeps anybody out. It sees commit and push typed to git: not what a program with its
own git does, what a merge or a rebase commits (a push still reads it), or what is written on the web page.
It reads text only: nothing packed, no picture, no UTF-16. A private JWK it sees when "kty" and the private part
are added together.
At a push it looks for an AI's signature only in what was committed under the address that git has here now.
An exception is for the person to decide. Ask, and write it into `allow` only on their word.
`own` names the person's own computers for a push over ssh: there only keys are refused. The guard asks `ssh -G` where the name leads, and only a name
without a dot, `*.local`, `*.ts.net` or a private address counts. Through a `ProxyJump`, a `ProxyCommand`, `localhost` or an ssh command of git's own it is
judged as public. It opens something, so add a host only on the person's word.
Whether an agent gets it, its own shell says: `command -v git` has to print `~/.oma/bin/git` with the whole path.
With `before`, a command of the person is asked first and may refuse any git command you type. While its file is not there, `up` leaves the
setting out, `up` and `check` say so, and the next `up` takes it. What it prints says why:
keep to it, and do not go round it.

**A command for `before`** is a file that may be executed, named by its whole path, from `/` or `~/`, without arguments. It gets the
words of the git command as its own, in the folder where git was typed, with the same environment and `GG_ASKING=yes`. Its input is empty.
- It is asked before **every** git command, also `status` and those that programs start, and git waits for it. So it has to be quick, and
  to end with 0 for all that it does not judge.
- With 0 git runs, and nobody sees what the command printed. With anything else git does not run and ends with 128, and what the command
  printed stands before the refusal. So it says there what to do instead.
- It may call git itself: that is not asked again. Nor is what git starts, such as a hook, or the git of Loading Dock.

`launcher` in a plugin of the person's own makes such a file. Here nobody pushes by force:

`Plugins/no-force/plugin.json`

```json
{ "plugin": 1, "looks": true, "what": "Stops a forced push of an agent" }
```

`Plugins/no-force/linux.sh`

```sh
up() {
  lay "$PLUGIN/no-force.sh" "$PROGRAM/no-force.sh"
  launcher no-force sh "$PROGRAM/no-force.sh"
}
```

`Plugins/no-force/mac.sh`

```sh
. "$PLUGIN/linux.sh"
```

`Plugins/no-force/no-force.sh`

```sh
push=
for word; do
  case $push$word in
    push) push="push " ;;
    'push -f' | 'push --force'* | 'push +'*) echo "Nobody pushes by force here. Ask Marta, or push to a new branch."; exit 1 ;;
  esac
done
exit 0
```

In the set it stands first, so that one `up` is enough:

`Sets/Guards.json`

```json
{ "plugins": { "no-force": {}, "git-guard": { "before": "~/.oma/bin/no-force" } } }
```
