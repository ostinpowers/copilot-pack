# This project

- This project changes <AWS accounts, Azure subscriptions, Linux servers and Windows servers> with <Terraform, Bicep, CloudFormation and scripts>.
- After a change, run these checks: <`terraform fmt -check` and `terraform validate`>, <`Invoke-Pester`>, <`shellcheck scripts/*.sh`>.

## The work on AWS, Azure and servers

- Before a command on AWS, Azure or a server, tell the owner where the command operates. Give the account or the subscription, the region, and the name of the server or the resource.
- First, run only the commands that read: `describe`, `list`, `show`.
- Before a change, write the procedure and its rollback: the commands that undo the change. Make the change only after the approval of the owner.
- Before a change with Terraform, Bicep or CloudFormation, get a preview: `terraform plan`, `what-if` or `create-change-set`. Then make only the changes that the preview shows.
- Keep the secrets in Azure Key Vault or in AWS Secrets Manager. The files `*.tfstate` and `.env` contain secrets: do not read them.
- Write the scripts for Windows servers in PowerShell 7, and the scripts for Linux servers in bash. If you run a script again, it must not make more changes. If a script has `-WhatIf` or `--dry-run`, use it first.
