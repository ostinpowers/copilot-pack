---
applyTo: "**/*.tf,**/*.tfvars"
---

# Terraform

- After a change, run `terraform fmt` and `terraform validate`.
- Pin the version of each module, and each version in `required_providers`.
- Do not put a secret in a `.tf` file or a `.tfvars` file. Use a variable with `sensitive = true`. Get its value from Azure Key Vault or AWS Secrets Manager.
- Give each variable and each output a `description`.
- Only `terraform` commands change the files `*.tfstate` and the remote backend of Terraform. Do not read these files.
