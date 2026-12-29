In plain words: what you agreed about how your product works is kept, and your agents hold each request against it.
Whether a repository uses Whycheck is for its people to say: never run `whycheck init` or `whycheck hook` unasked.
After Whycheck goes up, read "Before you upgrade" in `whycheck docs changelog`, then run `whycheck check`. It may ask some questions again; answer them with helpers, as always. Commit the new lines of `.whycheck/verdicts`.
In Codex, trust its hooks in `/hooks`.
