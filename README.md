# Copilot pack

Instruction files, skills, agents, hooks and settings for GitHub Copilot in
VS Code, on Windows and on macOS. They make Copilot fast, and they decrease
the number of tokens that it uses. They are for Claude Opus 5.5. Your
Copilot license or a policy of your organization can disable some of them.
Apply only the items that they let you use. The other items stay correct.

- [GUIDE.md](GUIDE.md): each type of file and setting that changes how
  Copilot operates, the tokens that it uses, and how to decrease them. Each
  rule has its source.
- [APPLY.md](APPLY.md): the steps that an agent does to apply this
  repository to a computer and a project.
- [PROMPT.md](PROMPT.md): the prompts to paste into Copilot Chat.
- [SOURCES.md](SOURCES.md): the pages of the vendors for each rule
  (2026-11-22), and the items that the pages do not give.

## The files of this repository

```
plugin.json                    the name, the version and the description of the plug-in;
                               VS Code installs the skills and the agents from it
skills/                        token-audit, cloud-read-first, server-change, iac-review,
                               handoff, official-docs, finish-change
com.github.copilot/agents/     researcher (low "effort") and implementer: short lists of functions
templates/user/                your files: the instruction file, settings.json, mcp-config.json, hooks/
templates/project/             the first files for a project with AWS, Azure, Linux servers or Windows servers:
                               .github/copilot-instructions.md, .github/instructions/, .vscode/settings.json
```

## Push it to GitHub

Use a folder that has only the files of this repository. Log in to the
GitHub CLI first. Then run:

```
git init -b main
git add .
git commit -m "Copilot pack"
gh repo create <repo> --public --source . --push
```

You can also make an empty repository on github.com. Select "Public" for it.
Then run `git remote add origin https://github.com/<you>/<repo>.git`
and `git push -u origin main`. After that, replace `<you>/<repo>` in
[PROMPT.md](PROMPT.md) with the name of the repository.

## Use it on a Windows laptop

Select the first method that your policies let you use.

1. **As a plug-in**: this method uses no tokens. In the settings of VS Code,
   enable `chat.plugins.enabled`. Then run **Chat: Install Plugin from
   Source** from the Command Palette. Enter `https://github.com/<you>/<repo>`.

   You start the skills with `/copilot-pack:<skill>`. VS Code adds the
   agents to the list of agents. Then run `/copilot-pack:token-audit` for the
   other items: the instruction files, the settings and the hooks.
2. **With a prompt**: open the project. Paste the first prompt of
   [PROMPT.md](PROMPT.md) into a new chat. The agent clones or reads this
   repository, and it measures your settings. Then it shows its procedure.
   It does not change a file before your approval.
3. **Without an agent**: copy these files into `%USERPROFILE%\.copilot\`:
   - `templates\user\instructions\*` into `instructions\`
   - `skills\*` into `skills\`
   - `com.github.copilot\agents\*` into `agents\`
   - `templates\user\hooks\guard.json` into `hooks\`.

   Then add the settings of `templates\user\settings.json` to
   `%APPDATA%\Code\User\settings.json`.

On macOS, do the same steps with `~/.copilot/` and
`~/Library/Application Support/Code/User/settings.json`.

## Make sure that it operates

- **Chat: Open Customizations** shows the instruction files, the skills and
  the agents.
- In a new chat, `/` shows the skills. If a request has the words of the
  description of a skill, the agent uses that skill.
- **Developer: Policy Diagnostics** shows the items that your organization
  disabled.
- Put the cursor on a message to see its credits, before the change and
  after the change. The difference is the number of credits that the change
  removes.

## Keep it correct

Copilot changes each month. Before you use a rule, read its source in
[SOURCES.md](SOURCES.md) again. The skill `official-docs` does this for you.
