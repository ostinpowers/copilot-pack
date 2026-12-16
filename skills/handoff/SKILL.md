---
name: handoff
description: "Writes a handoff at the end of a task or a day: Done, Left, Next, Unverified and Resume. Use before a new chat, or for 'handoff', 'wrap up', 'next session' or 'where we are'."
---

# Handoff

Write the condition of the task for a new chat. The new chat does not have
the memory of this chat, but it must continue the task. In a long chat, the
agent can ignore the decisions from the start of the chat. A new chat also
sends less text with each request.

## Steps

1. Get the facts from the project, not from your memory:
   - `git status --short`: the changes that are not committed, and the new
     files that are not in git (`??`).
   - `git log --oneline`, back to the first commit of this task: its
     commits.
   - The last run of the tests or the checks, and its result.
2. Write the handoff in this format. In each line, give the file, the
   command and the number:

   ```
   Handoff, <date>: <the task>
   Done: <the work that is done, with the commit hashes>
   Left: <the work of this task that is not done>
   Next: <the steps, in the sequence of their dependencies>
   Unverified: <the items that you did not examine, and the cause>
   Resume: <the first file to read and the first command to run>
   ```

   Keep it shorter than approximately 2,000 tokens (8,000 bytes). The
   number of its tokens must be less than the number of tokens of the chat
   that it replaces.

3. Write it in the file where the project keeps its status: its TODO, its
   plan or its notes. Use the format of that file. If the project has none
   of these files, give the handoff in the chat. Do not make a new file.
   The owner pastes it into the next chat.
4. If the owner tells you to write a handoff, this is the approval to
   change these files, and no other file. If the owner did not tell you,
   recommend a handoff. Then wait for the approval of the owner.

## Done when

- A new chat can continue the task from the handoff only.
