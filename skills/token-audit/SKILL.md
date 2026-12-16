---
name: token-audit
description: "Makes a list of the text that Copilot sends with each request, with changes that decrease it. Use for 'tokens', 'context' or 'optimise instructions, skills, agents, tools or settings'."
---

# Token audit

Find the text that uses tokens with each request. Recommend how to decrease
it. Do not change a file before the approval of the owner.

## Steps

1. Make a list of these items, read-only, with their sizes in bytes (a token
   is approximately four bytes):
   - The instruction files of the owner: `instructions\` and
     `copilot-instructions.md` in `$env:COPILOT_HOME`. If this variable is
     not set, they are in `$env:USERPROFILE\.copilot` (`~/.copilot` on
     macOS).
   - The copies that only the Local harness reads: the `prompts` folder of
     the VS Code profile (`$env:APPDATA\Code\User\prompts\`).
   - The files of the project: each `AGENTS.md`,
     `.github/copilot-instructions.md`, and each
     `.github/instructions/*.instructions.md` with its `applyTo`.
   - The skills and the agents: their count, and the length of each
     description.
   - The MCP servers in `mcp-config.json` and `.mcp.json`, and the number of
     functions of each server.
2. Find these problems:
   - The same rule in two files.
   - Text that the tool sends with each request, of more than approximately
     8 KB in total.
   - A description of the project that the agent can read in the files of
     the project.
   - A rule that a program applies, for example a linter or a program for
     the format of the code.
   - A procedure that must be in a skill.
   - `applyTo: "**"` on an instruction file that is only for some files.
   - An MCP server with all its functions (`"*"`), or a server that this
     project does not use.
   - MCP functions that are not "deferred": the tool sends all their text
     with each request. The 35 functions of GitHub use approximately 26,000
     tokens, and only 525 when they are "deferred".
   - An instruction file of the owner with more than approximately 800
     tokens (3,200 bytes). Put its procedures in skills, and the other text
     in files that a skill reads.
   - Skills that this work does not use, also the skills of extensions.
     VS Code 1.146 has no setting to stop one skill of an extension.
     `chat.useAgentSkills` stops all skills only in the Local harness. A
     disabled extension gives no skills.
   - Prompt files, because the Copilot harness does not read them.
3. Recommend each change in one line: the file, the change and the bytes
   that it removes. Then give the applicable methods:
   - a new chat for each task
   - the model and its "effort" for the task
   - `/compact` in a long chat.
4. Before you apply a change, get the approval of the owner. Before you
   replace a file, make a backup of it.

## Done when

- The owner has the list of the text that the tool sends with each request,
  with the sizes. The owner also has the changes, and the change that
  removes the most bytes is first.
