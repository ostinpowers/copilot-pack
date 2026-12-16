# Copilot in VS Code: fast, with a small number of tokens

This document tells how GitHub Copilot in VS Code can give good results
with a small number of tokens, on Windows and macOS. It is for each type of
file and setting that changes how Copilot operates. It is for Claude Opus
5.5, but most of its rules are also correct for other models. Each rule
gives its source in [SOURCES.md](SOURCES.md). If your Copilot license or a
policy disables a part of Copilot, ignore the rules for that part.

## The tokens of a request

The tool sends these items to the model with each request [S13]:

- the system prompt
- each instruction file that the tool sends with all requests
- the description of each function that is enabled
- the previous messages of the chat
- the files that you added to the chat
- the output of each function that the agent used.

With Copilot Business and Copilot Enterprise, each token has a price in AI
credits. One credit is $0.01. Copilot Enterprise gives 3,900 credits to
each user account in each month [S19]. For Claude Opus 5.5, the price of
1,000,000 input tokens is $4, or $0.20 if they come from the cache. The
price of 1,000,000 output tokens is $20 [S18].

These changes decrease the price. The first change decreases it the most:

1. Less text that the tool sends with each request: instruction files and
   functions.
2. Shorter chats: one task in each chat.
3. The correct model and "effort" for the task.
4. Short messages from the agent: the price of one output token is the
   price of five input tokens.
5. The same prefix of the prompt in each request: the price of the tokens
   from the cache is 1/20 of the usual price.

## Models, "effort" and credits

- Use Opus 5.5 for tasks that are not easy. Examples are the design of a
  system, and a failure with a cause that you must find in many steps. For
  output tokens, the price of Sonnet 5.5 is 50% of the price of Opus 5.5.
  Sonnet is satisfactory for most tasks with code. Haiku is satisfactory
  for easy tasks and for subagents [S18, S26].
- With a Copilot license that has a price, Auto selects a model for each
  task. Then the price is 10% lower [S20].
- The default "effort" is satisfactory. Increase it only if a measurement
  shows that the results are more correct with it. Decrease it for easy
  tasks and for subagents. Then the agent also uses functions a smaller
  number of times, with shorter text [S12, S23].
- Set the "effort" in the `>` menu of the list of models. The value stays
  the same until the end of the chat [S14].
- Select the model and the "effort" before the first prompt. If you change
  the "effort" during a chat, the tool cannot use the cache of the previous
  requests [S23].
- Keep the usual size of the context. Use the option of 1M tokens only when
  it is necessary [S17].
- These items show the price [S12]:
  - a message, when you put the cursor on it: its credits
  - the context control in the input field of the chat: the tokens and the
    price of the chat
  - the Copilot item on the Status Bar: the credits of the month.

## Chats and context

- Do one task in each chat. When the item of the work changes, start a new
  chat. For a different request for information during a task, use
  `/fork`. The new chat has the context of the task, and you do not write it
  again [S12].
- `/compact <focus>` makes a long chat shorter. VS Code also does this when
  the chat is near its limit, and then it can remove some information
  [S13].
- Add to the chat only the files that are necessary for the task, not
  folders. Let the agent find the other files [S12].
- When the agent finds text in files, that text is part of the context. Use
  `search.exclude` and `files.exclude` to remove these files from the results
  [S12]:
  - the files that programs make, for example in `dist` and `obj`
  - the dependencies, for example in `node_modules` and `.venv`
  - the files `*.tfstate`.
- Paste less text. Filter a long log or a long list before you paste it
  (`Select-String`, `Select-Object -First 50`, `head`). Then it uses only a
  small part of the tokens of the full text.

## Instructions

The tool sends the instruction files with each request. Thus, each line
uses tokens in each request [S3].

- Your instruction files, for the Copilot harness:
  `%USERPROFILE%\.copilot\instructions\*.instructions.md` and
  `%USERPROFILE%\.copilot\copilot-instructions.md` (`~/.copilot/` on macOS).
  Settings Sync does not copy them [S2, S6].
- The instruction files of a project: `.github/copilot-instructions.md` or
  `AGENTS.md`. Copilot uses each `AGENTS.md` from the top folder of the
  project to the folders of the work [S2].
- Put the rules for one type of file in
  `.github/instructions/<name>.instructions.md`. In `applyTo`, give the paths
  of these files, for example `**/*.tf`. The tool sends these rules only when
  the agent does work on one of these files [S2].
- Keep each rule in one file only. The Local harness reads instruction files
  from the VS Code profile (`%APPDATA%\Code\User\prompts\`). In a Local chat,
  a rule in that folder and in `~/.copilot` uses tokens two times [S6].
- Write only the commands, the paths and the rules that the agent cannot
  find in the project. Do not write the information that the code shows, or
  the rules that a linter applies [S2, S24].
- A Markdown link does not add the file of the link to the request. Write
  each necessary rule in the instruction file [S2].
- For Opus [S23]:
  - Write instructions that tell the agent to do something, not
    instructions that tell it not to do something. Give the cause of each
    rule.
  - Do not use strong words, for example `CRITICAL: you MUST`. With them,
    Opus applies a rule also where it is not applicable.
  - Tell the agent to give short messages.
  - Remove the lines "think carefully", and the instructions that tell the
    agent to examine its work again.
- Start with a small number of rules. Add a rule only for a failure that
  you saw [S24].

## Skills

The tool sends a skill in steps. Until a request agrees with its
description, the tool sends only the name and the description of the skill.
Thus, many skills use almost no tokens [S4, S25].

- The location: `%USERPROFILE%\.copilot\skills\<name>\SKILL.md` (or
  `%USERPROFILE%\.agents\skills\`). In a project: `.github/skills/`
  [S4, S21].
- `name`: the name must agree with `[a-z0-9]+(-[a-z0-9]+)*`, with a maximum
  of 64 characters. It must be the same as the name of the folder. If not,
  VS Code ignores the skill and gives no message [S4].
- `description`: a maximum of 1,024 characters, with the words of the
  requests for the skill [S4].
- The text of SKILL.md: less than 500 lines. Put long reference text in
  `references/`. Put a link to each of these files in SKILL.md, not in a
  different reference file [S25].
- `disable-model-invocation: true`: the agent does not select the skill. You
  start it with `/name` [S4].
- `context: fork` (VS Code: "experimental"): a subagent does the skill. Only
  its result goes back to the chat [S4].
- Put the procedures in skills, and the rules in instruction files [S3].

## Agents and subagents

- The location: `%USERPROFILE%\.copilot\agents\*.agent.md`, or
  `.github/agents/` in a project [S5].
- Give each agent a short `tools` list (`read`, `search`, `edit`, `execute`,
  `web`, `agent`, `todo`). Then each request has a smaller number of
  descriptions of functions [S5, S12].
- With `model` and `reasoning-effort`, an agent for information or for a
  small change has a lower price than the chat. `model` is a list in a
  sequence: the agent uses the first model that is available [S5].
- Use a strong model, for example Opus, to write the procedure. Give the
  small steps of the procedure to agents with a lower price. Do the very
  small tasks in the chat, because a subagent also uses tokens [S12].
- Copilot gives a task to an agent with its function `task`. Write
  "delegate to the researcher agent", not the name of a function [S6].
- For agents in the Copilot harness, it can be necessary to enable
  `github.copilot.chat.cli.customAgents.enabled` [S11].

## Functions and MCP servers

In this document, a function is an operation that an agent can do with VS
Code. For example, a function can read a file or run a command. VS Code
gives it the name "tool".

- Each request has the description of each function that is enabled. A
  request can have a maximum of 128 functions [S11, S12].
- Disable the servers and the functions that the project does not use:
  Chat: Open Customizations → Tools. VS Code keeps this setting for each
  harness [S8].
- In `%USERPROFILE%\.copilot\mcp-config.json`, give the list of the
  functions that you use, not `"*"` [S7].
- The URL `https://api.githubcopilot.com/mcp/x/repos/readonly` of the GitHub
  MCP server gives a small number of read-only functions for repositories.
  The default URL gives five groups of functions [S22].
- A CLI program (`az`, `aws`, `gh`) in the terminal can replace an MCP
  server that has many functions. Make its output short with `--query` and
  `-o table` [S12].

## Hooks

Use a hook for a rule that the agent must obey each time. A script makes
sure that the agent obeys the rule. Thus, the tool does not send the rule to
the model with each request [S16].

- The location: `%USERPROFILE%\.copilot\hooks\*.json`, or
  `.github/hooks/*.json` in a project [S16].
- The format: `{"version": 1, "hooks": {"preToolUse": [...]}}`. Each entry
  has a `powershell` command, a `bash` command and `timeoutSec`. It can also
  have `matcher`: the names of the functions that start the hook [S16].
- A `preToolUse` hook gives `permissionDecision` (`allow`, `ask` or `deny`)
  and its cause [S16].
- After a crash of a `preToolUse` hook, the tool rejects the function. After
  a timeout of the hook, the function runs. Thus, when a hook cannot read
  its input, it must stop without a crash (exit code 0) [S16].
- A `postToolUse` hook can replace the output of a function. For example, it
  can make a very long output shorter before the model reads it [S16].
- [templates/user/hooks/](templates/user/hooks/) gives the decision `ask`
  for each `git push`: VS Code then waits for the approval of the owner. It
  rejects `git push --force`, and it does not let the agent read a secret
  file. Its commands are in the JSON file, not in a script file. Thus, the
  `ExecutionPolicy` of PowerShell does not stop them.
- Each time that the agent uses a function that agrees with `matcher`, the
  tool starts a shell for the hook. Thus, use a small number of hooks. Let
  each `matcher` agree with only the necessary functions.
- Before you use a hook, do a test with a sample event as its input:

  ```powershell
  $cmd = (Get-Content "$env:USERPROFILE\.copilot\hooks\guard.json" -Raw | ConvertFrom-Json).hooks.preToolUse[0].powershell
  '{"toolName":"bash","toolArgs":{"command":"git push"}}' | powershell -NoProfile -Command $cmd
  ```

  The correct output shows the decision `ask`.

## Plug-ins

- A plug-in contains skills, agents, hooks and MCP servers. You install it
  from the URL of its Git repository: Chat: Install Plugin from Source, or
  Customizations → Plugins → `+`. First, enable `chat.plugins.enabled`
  [S10].
- You start the skills of a plug-in with `/<plugin>:<skill>` [S10]. This
  repository is a plug-in.

## Settings

These are the settings of
[templates/user/settings.json](templates/user/settings.json), with their
causes [S9, S11]:

- `chat.tools.compressOutput.enabled`: the output of the terminal is shorter
  (preview).
- `github.copilot.chat.summarizeAgentConversationHistory.enabled`: when a
  chat is too long, the tool makes a summary of it, and the chat does not
  stop with an error. The default value is on.
- `chat.tools.terminal.autoApprove`: the commands that agree with its
  entries run without a request for approval. The template has entries only
  for read-only commands. Copilot reads this setting only from the User
  settings.
- `chat.agentHost.agentDebugLog.enabled`: Agent Debug Logs shows the tokens,
  the functions that the agent used, and the tokens from the cache, for each
  chat.
- `chat.agent.maxRequests` (the default value is 25): the maximum number of
  requests for one of your messages. It stops an agent that does not stop.

## The terminal on Windows

- Copilot runs commands with its shell function. Only the Local harness uses
  the settings of the terminal of VS Code [S8].
- `chat.agentHost.shellTool.initScript.enabled` runs your PowerShell
  profiles before each command. The default value is off, and the commands
  are faster when it is off [S11].
- Each hook has a `powershell` command [S16].

## The policies of an organization

An organization can disable parts of Copilot. Developer: Policy Diagnostics
shows the policies of your organization [S15]. These policies can disable
parts of this repository:

- `ChatPluginsEnabled`: the plug-ins.
- The GitHub policy "MCP servers in Copilot", `ChatMCP` and
  `allowedMcpServers`: the MCP servers [S15, S22].
- "Editor preview features", when it is off: the "marketplace" and the
  "connectors" [S15].
- `ChatAllowManagedHooksOnly`: your hooks [S15].
- `ChatStrictPluginOnlyCustomization`: the skills, the agents and the
  instruction files that are not in a plug-in [S15].
- `ChatAgentNetworkFilter`, with an allowlist of domains: the sites that the
  function `fetch` can read [S15].
- The organization selects the models that you can use [S15, S17].

## Measure, then decrease

- Agent Debug Logs shows the tokens, the functions and the time of each
  chat. The Cache Explorer shows the tokens that came from the cache [S12].
- The extension Chat Customizations Evaluations finds these rules [S27]:
  - the rules that are not clear
  - the rules that do not agree with other rules
  - the rules that have too many parts.
- After each change, do one usual task in a new chat. Compare its credits
  with the credits of the same task before the change [S12].
