---
name: cloud-read-first
description: "Examines AWS or Azure with read-only CLI commands. First it finds the account or the subscription and the region, and it keeps the output short. Use before a change on AWS or Azure, or for a request about their resources."
---

# AWS and Azure: read first

## Steps

1. First, find the account and the region (AWS), or the subscription
   (Azure):
   - AWS: `aws sts get-caller-identity` and `aws configure get region`.
   - Azure: `az account show --query "{name:name, id:id}" -o table`.

   Give them to the owner before the other commands. For this step, do not
   wait for the approval of the owner.
2. Use only the commands that read, for example `describe`, `list`, `show`
   and `get`.
3. Make each command read only one resource group, one tag or one name. Select
   the fields with `--query`. Show the output with `-o table`, or with
   `--output text` (AWS) or `-o tsv` (Azure). Use `--max-items` to make the
   lists shorter.
4. Filter a large result before you read it. Do not put a full JSON list
   into the chat.
5. For a change (for example `create`, `update`, `delete`, `start`, `stop`,
   `scale` or `tag`), give the owner a procedure. Give its rollback and its
   price. Make the change only after the approval of the owner.
6. Do not show keys, connection strings or tokens. Give the name of the
   secret in Azure Key Vault or in AWS Secrets Manager.

## Done when

- The message gives the account or the subscription, and the region, of the
  information. It gives each command that you used, word for word.
