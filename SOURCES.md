# Sources

Each rule in this repository gives the ID of its source, for example `[S4]`.
The date when an agent read the pages: 2026-11-22. Copilot changes each
month. Before you use a rule, read its page again.

## VS Code

- **S1** Agent harnesses: https://code.visualstudio.com/docs/agents/run/agent-harnesses
- **S2** Custom instructions reference: https://code.visualstudio.com/docs/agents/reference/custom-instructions-reference
- **S3** Customization concepts: https://code.visualstudio.com/docs/agents/concepts/customization
- **S4** Agent skills: https://code.visualstudio.com/docs/agent-customization/agent-skills
- **S5** Custom agent file reference: https://code.visualstudio.com/docs/agents/reference/custom-agent-file-reference
- **S6** Migrate customizations: https://code.visualstudio.com/docs/agent-customization/migrate-customizations
- **S7** MCP configuration reference: https://code.visualstudio.com/docs/agents/reference/mcp-configuration
- **S8** Tools, and the tools reference: https://code.visualstudio.com/docs/agents/run/tools,
  https://code.visualstudio.com/docs/agents/reference/tools-reference
- **S9** Approvals: https://code.visualstudio.com/docs/agents/run/approvals
- **S10** Agent plugins, and the plugin reference: https://code.visualstudio.com/docs/agent-customization/agent-plugins,
  https://code.visualstudio.com/docs/agents/reference/agent-plugin-reference
- **S11** AI settings reference: https://code.visualstudio.com/docs/agents/reference/ai-settings
- **S12** Optimize usage: https://code.visualstudio.com/docs/agents/guides/optimize-usage
- **S13** Context: https://code.visualstudio.com/docs/agents/concepts/context
- **S14** Language models: https://code.visualstudio.com/docs/copilot/customization/language-models
- **S15** Enterprise AI settings: https://code.visualstudio.com/docs/enterprise/manage-ai-settings
- **S27** Customization overview: https://code.visualstudio.com/docs/agent-customization/overview

## GitHub

- **S16** Hooks reference: https://docs.github.com/en/copilot/reference/hooks-reference
- **S17** Supported models: https://docs.github.com/en/copilot/reference/ai-models/supported-models
- **S18** Models and pricing: https://docs.github.com/en/copilot/reference/copilot-billing/models-and-pricing
- **S19** Billing for organizations and enterprises: https://docs.github.com/en/copilot/concepts/billing-and-usage/organizations-and-enterprises/billing
- **S20** Auto model selection: https://docs.github.com/en/copilot/concepts/auto-model-selection
- **S21** About agent skills: https://docs.github.com/en/copilot/concepts/agents/about-agent-skills
- **S22** GitHub MCP server: https://github.com/github/github-mcp-server (README,
  docs/remote-server.md, docs/policies-and-governance.md)

## Anthropic and Agent Skills

- **S23** Prompting Claude: https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices,
  https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5-5,
  https://platform.claude.com/docs/en/build-with-claude/effort
- **S24** Effective context engineering: https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents
- **S25** Agent Skills specification: https://agentskills.io/specification
- **S26** Claude Code costs: https://code.claude.com/docs/en/costs

## Items without evidence

- No page gives the Windows path of `~/.copilot` for the instruction files,
  the skills and the agents. The documents give `~` as the folder of the
  user account. For hooks, they give `%USERPROFILE%\.copilot\hooks\`. This
  repository uses `%USERPROFILE%\.copilot\` for all of them [S2, S16].
- No page gives the shell that the Copilot harness uses on Windows:
  PowerShell 7 or Windows PowerShell 5.1.
- No page gives the `prompts` folder of the VS Code profile on Windows.
  This repository uses `%APPDATA%\Code\User\prompts\`, because VS Code keeps
  the User settings in `%APPDATA%\Code\User\`.
- For `github.copilot.chat.cli.customAgents.enabled`, the pages give only
  "custom agents in Copilot harness sessions" [S11]. They do not give all
  the functions that it enables.
- The documents give no list of the model IDs for the field `model` of an
  agent [S5]. VS Code shows them when you type the value.
