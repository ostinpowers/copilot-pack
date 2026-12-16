---
applyTo: "**/*.ps1,**/*.psm1,**/*.psd1"
---

# PowerShell

- Write the scripts for PowerShell 7, unless a script must run on Windows PowerShell 5.1. Tell the owner the version that each script is for.
- Put `Set-StrictMode -Version Latest` and `$ErrorActionPreference = 'Stop'` at the top of each script.
- Give `-WhatIf` to each `function` that makes changes, with `[CmdletBinding(SupportsShouldProcess)]`.
- Use only the approved verbs of PowerShell (`Get-Verb`). If the computer has `Invoke-ScriptAnalyzer`, run it on each file that you changed.
