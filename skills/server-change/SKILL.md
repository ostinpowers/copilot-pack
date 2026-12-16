---
name: server-change
description: "Makes one change on a Linux or Windows server. First, it makes sure that it is on the correct server, reads its condition and makes a backup. Then it makes the change, makes sure that the server operates correctly, and keeps the rollback. Use for a change to the configuration, a service or a package of a server."
---

# A change on a server

## Steps

1. Make sure that the server is the correct one: read its host name and its
   operating system (`hostnamectl` or `Get-ComputerInfo -Property CsName, OsName, OsVersion`).
2. Read its condition before the change:
   - the file or the setting that you change
   - the service: `systemctl status <service>` or `Get-Service <service>`
   - the last 50 lines of the log: `journalctl -u <service> -n 50` or
     `Get-WinEvent -LogName System -MaxEvents 50`.
3. Before the change, write its rollback in the procedure for the owner.
   The rollback is the full text of each command that undoes the change.
4. Make a backup of each file that you change, with the date in its name:
   `cp -p <file> <file>.bak-$(date +%F)` or
   `Copy-Item <file> "<file>.bak-$(Get-Date -Format yyyy-MM-dd)"`.
5. Give the procedure to the owner. Then wait for the approval of the owner.
   After the approval, if the program has a preview option (`-WhatIf`,
   `--dry-run`, `--check`), run the preview before the change.
6. Make one change. Then make sure that the server operates correctly:
   - the service operates
   - the service responds to a request on its port
   - the log has no errors after the change.
7. If one of these checks fails, do the rollback. Then tell the owner.

## Done when

- The server operates correctly with the change. The owner has the name of
  the backup file and the rollback.
