# Prompts

Paste one of these prompts into Copilot Chat in VS Code. Use a new chat.
Before you paste the prompt, use *File*, *Open Folder* in VS Code to select
the folder of the project. Replace `<you>/<repo>` with
the GitHub account and the name of this repository. For these prompts,
Sonnet or Auto is sufficient, because the agent only reads and compares
files. Opus has a higher price.

## Apply all the applicable items

```
Read the GitHub repository https://github.com/<you>/<repo>. You can read it without a login.
If you can run git, clone it one time:
git clone --depth 1 https://github.com/<you>/<repo> "$env:TEMP\copilot-pack"
Then read its files from that folder.
If you cannot run git, get https://raw.githubusercontent.com/<you>/<repo>/main/APPLY.md.
Then get only the files that APPLY.md tells you to read.
Do the steps of APPLY.md for the Copilot settings of the owner and for this project.
First, read and measure. Then compare with GUIDE.md.
Then show the procedure: one line for each change, with the bytes that it removes.
Do not change a file before the approval of the owner.
Make a backup of each file that you replace.
If a policy of the organization disables an item, do not apply that item.
Tell the owner the name of the policy.
```

## Only an audit

```
Use APPLY.md and GUIDE.md from https://github.com/<you>/<repo>.
Examine the number of tokens that the Copilot settings of the owner and of this project use:
- the text that the tool sends with each request, with its size
- the MCP functions that are enabled
- the five changes that remove the most tokens.
Read only. Do not change a file.
```

## After you install the repository as a plug-in

```
/copilot-pack:token-audit
```

## After the work

Delete the copy of the repository:
`Remove-Item -Recurse -Force "$env:TEMP\copilot-pack"`.
