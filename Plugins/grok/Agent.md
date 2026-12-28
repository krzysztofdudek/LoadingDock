It needs an account of xAI. Signing in is the person's: `grok login --device-auth` shows a link and a code, which they
open on any computer.
It renews itself. On Linux it needs glibc 2.28 or newer.
Its installer also makes the commands `agent`, `agent-host`, `cursor-agent` and `gork`.
What is set here lies in `~/.grok/managed_config.toml`. What the person picks in Grok is saved in `config.toml`, and
holds over it. A company may send a `managed_config.toml` of its own, and then the plugin waits.
It has no setting for how long a conversation may grow in tokens.
It reads the skills and plugins of Claude Code by itself, also where Loading Dock gave it nothing.
A hook of an agent plugin at the start of a conversation says nothing to it: Grok Build reads no text from such a hook.
It looks into `~/.oma/bin` last, as the person's terminal does. So it does not get `git-guard`.
