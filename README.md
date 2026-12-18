# Copilot pack

Instruction files, skills, agents, hooks and settings for GitHub Copilot in
VS Code, on Windows and on macOS. They make Copilot fast, and they decrease
the number of tokens that it uses. They are for Claude Opus 5.5. Your
Copilot license or a policy of your organization can disable some of them.
Apply only the items that they let you use. The other items stay correct.

On macOS, install.sh also gives the instruction file and the skills to
other AI programs: Claude Code, Codex, Gemini CLI, Antigravity, Ollama,
ChatGPT and Claude.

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
install.sh                     sets the AI programs of a Mac with the files of this repository
programs.tsv                   the programs that install.sh sets, their folders and the pages of their vendors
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

## Use it on a Mac: install.sh

Use this method first on macOS. The script finds the AI programs of the
Mac. Then it puts the files of this repository in the folders of each
program. It changes a file only after your yes.

1. Clone the repository, and open its folder in Terminal:

   ```
   git clone https://github.com/<you>/<repo>.git
   cd <repo>
   ```

2. See the plan. `--check` changes nothing:

   ```
   ./install.sh --check
   ```

3. Run the script. It shows the plan again, and it waits for `y`:

   ```
   ./install.sh
   ```

The script finds each program of programs.tsv by its app in /Applications
or ~/Applications, or by its command in PATH. It sets only the programs
that it finds:

- **VS Code:** in ~/.copilot, it puts links to the instruction file, the
  skills, the agents and the hook. It adds the settings of
  templates/user/settings.json and templates/user/mcp-config.json that your
  files do not have. Your lines and your comments stay. The script does not
  change a setting that you have. If its value is different, the plan shows
  it as `differs`, with the 2 values.
- **Claude Code, Codex, Gemini CLI and Antigravity:** the script writes the
  text of the instruction file in CLAUDE.md, AGENTS.md or GEMINI.md. It
  writes it between the lines `<!-- copilot-pack start -->` and
  `<!-- copilot-pack end -->`. Your text that is not between these lines
  stays. Each skill gets a link in the folder of the program.
- **Ollama:** a new model, copilot-pack, with the instruction file as its
  SYSTEM. The script shows the models of Ollama, and you select the model
  for FROM. Ollama must run, and it must have a model. The script does not
  start Ollama.
- **ChatGPT and Claude, the apps:** your account keeps their instructions.
  Thus, the script puts the text on the clipboard, and it shows where to
  paste it. For Claude, it also makes a .zip file for each skill in
  ~/.copilot-pack/zips/claude, and it shows how to upload it. The script
  shows these steps again only when the text changes. ChatGPT Free and Go
  keep only 1,500 characters.

Before the script changes a file, it copies the file to a folder in
~/.copilot-pack/backup (one folder for each run). The script does not
change a file or a folder with the same name that it did not write. The
plan shows it as `keep`. If ~/.codex/AGENTS.override.md has text, Codex
reads it and not AGENTS.md. The script tells you, and it does not change
that file. The script uses $COPILOT_HOME, $CLAUDE_CONFIG_DIR and
$CODEX_HOME if they have a value.

Each run does `git pull --ff-only` first. The script also writes the hook
.git/hooks/post-merge in the clone. After a `git pull` in a terminal, the
hook shows the changed files and the plan. Then it waits for your yes. If
`core.hooksPath` has a value, Git does not run this hook. Then run
./install.sh after each pull.

`--with <folder>` gives your own files. A file in
`<folder>/instructions/<id>/` replaces the instruction file for that
program, and `<folder>/skills/<name>/` replaces the skill with the same
name. `<folder>/settings/<id>/settings.json` or `mcp-config.json` replaces
the template of those settings. The column `id` of programs.tsv gives the
names of the programs.

`--only <item>` sets only the rows of programs.tsv with that item, for
example `./install.sh --only settings`. Then the script does not write the
hook.

On Linux, the script stops. In WSL, it tells you to use install.ps1 in
PowerShell. At this time, this repository has no install.ps1. On Windows,
use the methods below.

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

On macOS without install.sh, do the same steps with `~/.copilot/` and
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
