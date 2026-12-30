# Working in Loading Dock

- Design: `docs/design.md` says how it works, `docs/decisions.md` what was decided and why, `docs/tried.md` what was tried with real programs and what nobody has tried. The forms of the files stand in the skills, because agents read them there. Changes start in these, with the skill drawing-board.
- Law: `.lawcheck/`. Whoever writes code does not touch it, new types included.
- Design by the skill Drawing Board and test by the skill Proving Ground. One part of them is left out here: nobody plants faults or mistakes on purpose, not in the code, the tests or the design. Quick tests: `test/run [word]`. The real thing in a container: `test/real`.
- Plain `sh` and `awk`, no packages. It has to run on a Mac as it comes: bash 3.2 as `sh`, and the awk of BSD. One exception: a program that runs on Linux alone and is taken from elsewhere, with its licence and its author named, keeps its language, in a folder that the law names (type `linux-program`). Where it can only be asked in that language, a small piece of ours stands beside it, in one file marked as ours, with its own test.
- The skills are for an agent that has never heard of this, with a person who does not program. What a good agent does by itself does not stand there. What it cannot know does, or the program prints it.
- This repository is public, and every push is seen at once. No real name of a computer, a client, a project or a person, no address, no key and no path of somebody's disk stands in a file, a test or a commit message. Examples are invented.
- Everything in it is in English.
