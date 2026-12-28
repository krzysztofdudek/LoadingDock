# Working in Loading Dock

- Design: `docs/design.md`. The forms of the files stand in the skills, because agents read them there. Changes start in these, with the skill drawing-board.
- Law: `.lawcheck/`. Whoever writes code does not touch it, new types included.
- Before you speed up, mend, move or take away a test, open the skill proving-ground. No planted faults and no simulator here, also where a skill asks for them: ordinary tests for what breaks easily, one reading, then live on a real computer. Quick tests: `test/run [word]`. The real thing in a container: `test/real`.
- Plain `sh` and `awk`, no packages. It has to run on a Mac as it comes: bash 3.2 as `sh`, and the awk of BSD.
- The skills are for an agent that has never heard of this, with a person who does not program. What a good agent does by itself does not stand there. What it cannot know does, or the program prints it.
- This repository is public, and every push is seen at once. No real name of a computer, a client, a project or a person, no address, no key and no path of somebody's disk stands in a file, a test or a commit message. Examples are invented.
- Everything in it is in English.
