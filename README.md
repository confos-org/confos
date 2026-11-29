# ConfOS

ConfOS is the reference implementation of Configuration as Law: an operating system in which a plain text
declaration is the law of the computer. What the declaration records is installed, set up and allowed to run; what it
does not record is refused, root included, and removing a line removes what it brought. Every program of ConfOS is
built from its source text by a recipe of this tree; there is no package of any other distribution inside.

## The three texts

- *What is ConfOS*: what "law" means, how it differs from describing a desired result, and how ConfOS was checked
  (`book/what-is-confos/`).
- *Building ConfOS*: from an ordinary Linux computer to a ConfOS that boots on your own machine and rebuilds itself
  (`book/building-confos/`).
- *Living in ConfOS*: the declaration day by day: programs, accounts, the network, an opened folder for your own code,
  updates, and what to do when the system refuses (`book/living-in-confos/`).

The texts are Markdown; `book/render.sh` makes the web pages, the single page, the archive and the PDF of each.

## Addresses

| What | Address |
|---|---|
| The site | <https://confos.org> |
| This repository | <https://github.com/confos-org/confos> |
| Reporting a problem | <https://github.com/confos-org/confos/issues> |
| The sources one by one, with `SHA256SUMS` | <https://dl.confos.org/sources/0.84/> |
| All sources in one archive | <https://github.com/confos-org/confos/releases/download/0.84/confos-0.84-sources.tar> |
| The records of the checks | <https://github.com/Yakyman/configuration-as-law>, folders `confos-check-v5` (the cases) and `records-confos-v5` (the reports of the runs) |

## How to build

Read *Building ConfOS*. There is no installation image for download: you build the system yourself, by the book,
from the sources and this tree.

## What is in this tree

- `recipes/`: one recipe per package; `FORMAT.md` describes the recipe and the package format `confpkg`.
- `tools/`: the package tool `confpkg` and the assembler `confos-assemble`.
- `files/`: the files of ConfOS itself (the program `confos`, the boot, the guards of the programs that execute code,
  the kernel configuration).
- `scripts/`: the scripts of the build and of the checks; `declarations/`: example declarations.
- `sources.tsv`, `sources.urls`: every source file with its version, address, SHA-256 and licence.
- `PROCEDURE.md` (the commands of the build in order), `INTERFACE.md` (the declaration, the boot, the layout of the
  disk), `EXECUTORS.md` (every program that can execute code and how it is closed), `BASE.md` (the reason for every
  package), `V5.md` (the definition, statement by statement), `LAW-PORT.md`, `HARDWARE.md`, `NOTES-VERSIONS.md`,
  `REBUILD.tsv` and `REBUILD-LAW.tsv` (the system rebuilt by itself, without and with the law in force).

## Licence

The code of ConfOS is under the MIT licence (`LICENSE`). The programs it builds keep their own licences
(`sources.tsv`).
