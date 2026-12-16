---
name: official-docs
description: "Gives facts for the installed version from the documents ('docs') and the release notes of the vendor, with quotes. Use for each request about a version, an option, a setting or an API of a program."
---

# The documents of the vendor first

Give the facts that the vendor gives for the installed version, and show
the evidence.

## Steps

1. Find the item that the fact is about: the program, the setting, the
   option, the path or the limit.
2. Find the installed version in one of these sources:
   - the `--version` of the program
   - the file of the project that pins the versions
   - the program that installed it.

   If you cannot find the version, tell the owner.
3. Read the pages of the vendor about it. First read the site of its
   documents. Then read the release notes (or the CHANGELOG) of that
   version. If the site does not respond, read the documents in the
   repository of the vendor. Tell the owner about it. Use only the pages of
   the vendor as sources.
4. A correction or a function "since version X" is correct only if the
   installed version has it. Read the release notes of the installed
   version. A vendor can also put a correction into a previous version, or
   change the name of a function.
5. Get only the page or the section that gives the fact. Do not get full
   sites or large source files. For each request of the owner, get a
   maximum of five pages.
6. Give the evidence first: the line word for word, its URL and the date
   when you read it. Then give the conclusion. Then give a short list of
   the items that you could not examine.

## Done when

- Each fact about the program has a quote and its link.
