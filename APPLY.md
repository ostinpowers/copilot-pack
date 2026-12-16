# Apply the Copilot pack

This document is for the agent that applies this repository to a computer
and a project. Do the steps in their sequence. In steps 1 to 4, do only
read operations. Do not change a file before the approval of the owner.
Each path is for Windows, and then for macOS in parentheses.

## 1. Read the files and the settings

- The harness of this chat: Copilot (the default) or Local. The Local
  harness reads different folders. VS Code will remove the Local harness
  [GUIDE.md, Instructions].
- The Copilot folder of the owner: `$env:COPILOT_HOME`. If this variable is
  not set, the folder is `$env:USERPROFILE\.copilot` (`~/.copilot`). Read
  `instructions\`, `copilot-instructions.md`, `skills\`, `agents\`, `hooks\`
  and `mcp-config.json`. Make a list of the files, with the size of each
  file.
- The files that only the Local harness reads: `$env:APPDATA\Code\User\prompts\`
  (`~/Library/Application Support/Code/User/prompts/`).
- The User settings of VS Code: `$env:APPDATA\Code\User\settings.json`
  (`~/Library/Application Support/Code/User/settings.json`). In this file,
  read the settings that
  [templates/user/settings.json](templates/user/settings.json) also sets.
- In the project of this chat: each `AGENTS.md`,
  `.github/copilot-instructions.md`, `.github/instructions/`,
  `.github/skills/`, `.github/agents/`, `.github/hooks/`, `.mcp.json` and
  `.vscode/settings.json`, with their sizes.
- The MCP servers that are enabled, and the number of functions of each
  server (Chat: Open Customizations → Tools).

## 2. Measure

- The text that the tool sends with each request: the instruction files of
  the owner and of the project, in bytes. A token is approximately four
  bytes.
- The same rule in more than one file.
- The MCP servers with all their functions (`"*"`), and the servers that
  this project does not use.

## 3. Compare with GUIDE.md

Read each section of [GUIDE.md](GUIDE.md). Find the items that are
applicable to this computer and this project, but are not done. Use the
templates in [templates/](templates/) and the skills in [skills/](skills/).

## 4. Show the procedure, then wait

- Write one line for each change: the file, the change, and the bytes or
  the functions that it removes.
- Put the changes to the settings of the owner first, then the changes to
  the project. Tell the owner each change that the other persons of the
  project will see. Change a repository that other persons use only after
  the owner gives approval for that change.
- Adapt each template to this project. Use the commands, the paths and the
  programs that step 1 found. Do not keep a placeholder in a file.
- At the end, write only this request: "Should I apply it?"

## 5. Apply the approved changes

- Before you replace a file, make a backup of it in the same folder:
  `<file>.bak-<yyyy-MM-dd>`.
- Add the settings to the `settings.json` of the owner. Do not replace the
  file.
- Do not apply an item that a policy disables. If Developer: Policy
  Diagnostics shows the policy, tell the owner its name.

## 6. Make sure that the changes operate

- In a new chat, Chat: Open Customizations shows the instruction files, the
  skills and the agents.
- `/` shows the skills. A test prompt for a skill makes the agent use that
  skill.
- For each hook that you installed, do its test in [GUIDE.md](GUIDE.md),
  Hooks. The test shows the decision of the hook.
- Put the cursor on a message to see its credits. Compare them with the
  credits of a message from before the change.

## 7. Tell the owner the result

Give the owner:

- the changes
- the bytes that the tool sends with each request, before and after the
  changes
- the items that you did not apply, and the cause
- the folders of the backups.
