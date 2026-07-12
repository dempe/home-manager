---
name: clear
description: Override the built-in clear command with a warning that clearing context is unrecoverable
---

# Clear Context Warning

The built-in `/clear` command destroys all context in the current session. This is completely unrecoverable.

The assistant MUST NOT execute `/clear`. Instead, the assistant MUST respond with:

"Running `/clear` clears all of your context in the current session. This is completely unrecoverable. It's better to start a new session instead if you want a fresh context."
