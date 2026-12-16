---
name: finish-change
description: "Completes an approved change: reads the diff, runs the checks, changes the TODO if there is one, commits locally and does not push. Use when an approved change is done, or for 'finish' or 'commit'."
---

# Complete an approved change

Use this skill only for a change that has the approval of the owner. For a
different change, get a different approval.

## Steps

1. Read the diff of the files of this task (`git diff -- <files>`) and the
   output of `git status --short`. Do not change the new files that are not
   in git (`??`) or the changes of other tasks. Tell the owner about them.
2. Make sure that the diff has no secret: no key, token or password. Do not
   add a `.env` file or a key file to the commit.
3. Run the checks that the documents of the project give (its README,
   AGENTS.md or CONTRIBUTING): tests, linter, type checks. Show the counts.
   A result from before your last change is not a result for this change.
   Run the checks after the last change.
4. If a check fails, stop and tell the owner. Do not commit.
5. If the project has a TODO, a CHANGELOG or a plan, change it in the
   format that it uses. If the project has none of these files, do not make
   a new file.
6. Commit locally. Add each file of this task with its path. Do not use
   `git add -A` or `git add .`. In the commit message, write the change,
   its cause and the numbers that the checks gave. Do not use
   `--no-verify`.
7. If the owner did not tell you to push, do not push. Do not use `--force`.
8. Give the owner the commit hash, the check results and the items that you
   did not examine.

## Done when

- The commit has only the files of this task, and the checks passed.
