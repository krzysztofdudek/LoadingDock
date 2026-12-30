In plain words: your agents check their code against the rules that its repository has written down.
A repository decides for itself: never run `lawcheck init` or `lawcheck guard` unasked, and leave a `runner` in `.lawcheck/config.yaml`.
Before the version goes up: first on every computer and CI job, then in a project's own copy, and only then may a law use a key or the number of the new one.
After it, read "Before you upgrade" in `lawcheck docs changelog` and follow `lawcheck docs upgrade`: `lawcheck doctor`, and once `lawcheck check --full`. Where Codex's hook changed, trust it in `/hooks`.
