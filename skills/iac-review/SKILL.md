---
name: iac-review
description: "Examines the preview of a change before a deployment: the output of `terraform plan`, a Bicep what-if or a CloudFormation change set. It shows the resources that the change adds, changes, replaces or deletes, and the risks. Use before `terraform apply` or a deployment."
---

# Examine the preview before a change

## Steps

1. Make the preview. Do not change a resource:
   - Terraform: `terraform plan -out=tfplan`, then `terraform show -no-color tfplan`.
   - Bicep: `az deployment group what-if --resource-group <group> --template-file <file>`.
   - CloudFormation: `aws cloudformation create-change-set ...`, then
     `aws cloudformation describe-change-set ...`.
2. Filter the preview before you read it. Read the lines that delete or
   replace a resource (`-/+`, `forces replacement`), and the lines that
   change access.
3. Give the owner the changes in four groups:
   - the resources that the change deletes or replaces
   - access: permissions, policies, firewall rules, and access from the
     internet
   - data: databases, disks, storage accounts, S3 and keys (Key Vault,
     KMS)
   - the number of the other changes.
4. Tell the owner about drift, and about each change that is not in the
   request.
5. Apply the change only after the approval of the owner. For Terraform,
   apply only the file that the owner examined: `terraform apply tfplan`.

## Done when

- The owner has the four groups. You applied no change without the
  approval of the owner.
