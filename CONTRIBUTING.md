# Contributing

This repository is public, and every push is seen at once. Use invented names in examples, tests and commit messages, such as Marta Quill and her computers Desk and Attic. Leave out real names, addresses, paths of your disk and keys. Everything is in English.

## Report a fault

[Open an issue](https://github.com/krzysztofdudek/LoadingDock/issues/new/choose). The form asks for the version, the system and the line that was printed. A security fault goes another way: see [SECURITY.md](SECURITY.md).

## Try a change

```
sh test/run           # the quick tests, on Linux, with git and python3
sh test/run secret    # only those with this word in their name
sh test/real          # the whole of it in a container, with Docker and the internet
```

All of `test/run` takes long. While you work, run the tests that your change touches.

The code is plain `sh` and `awk`. It has to run on a Mac as it comes: bash 3.2 as `sh`, and the awk of BSD. CI also reads the scripts with ShellCheck; `.shellcheckrc` says what it passes over.

## The law

[Lawcheck](https://github.com/krzysztofdudek/Lawcheck) checks each file against the rules in `.lawcheck/`. Run `lawcheck check` before you commit, and change the code, not the rules.

## What is not taken in

- A new ability of the core that nobody has talked over. Open an issue first.
- A package that the core would need.
- Another language. The one exception is a program for Linux that is taken from elsewhere, with its licence and author.
