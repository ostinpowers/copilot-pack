---
applyTo: "**/*.bicep,**/*.bicepparam"
---

# Bicep

- After a change, run `az bicep build --file <file>` and `az bicep lint --file <file>`.
- Put `@secure()` on each parameter that has a secret. Do not put a secret in a `.bicepparam` file.
- Before a deployment, get a preview with `az deployment group what-if`.
