---
applyTo: "**/*.sh"
---

# Bash

- Put `set -euo pipefail` at the top of each script. Put each variable in quotation marks.
- If the computer has `shellcheck`, run it on each script that you changed.
- If you run a script again, it must not make more changes.
