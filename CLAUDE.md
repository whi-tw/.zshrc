# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A zsh config split into many small files. `~/.zshrc` is **generated** from them by `make`, not loaded as a directory at runtime. Never edit `~/.zshrc` directly (it is installed read-only, mode 400) — edit the source files here and rebuild.

## Commands

- `make` — build `build/.zshrc` and install it to `~/.zshrc` (always rebuilds; `.FORCE`). Open a new shell (or `exec zsh`) to test.
- `zsh -n ~/.zshrc` — syntax-check the installed build. `zsh -ic 'echo ok'` as a smoke test prints a gitstatus "Restart Zsh to retry" message when run from a non-interactive tool, which doesn't mean the config is broken.
- `make profiling` — same, but also includes `.profiling/*.zsh` (wraps the config in `zsh/zprof`; writes a report to `/tmp/zprof_*`).
- `scripts/detect-os.zsh` — prints the OS identifier used to pick `os-specific/<os>/`.
- `scripts/sort_files.py <files...>` — prints the resulting load order.
- Tests (only for the sorter): `cd scripts && python3 -m unittest test_sort_files`
- Lint: `scripts/lint` (super-linter via Docker); `pre-commit run -a` (gitleaks, markdownlint, black, mypy, doctoc, etc.).

## Build architecture

`Makefile` collects `./*.zsh` plus `os-specific/$(OS)/*.zsh`, `scripts/sort_files.py` orders them, and `scripts/build_zshrc.zsh` concatenates them under `##### file #####` banners into `build/.zshrc`. It also:

- emits `export __ZSHRC_SOURCE_DIR=<repo path>` at the top;
- strips `# Description:` lines (used as the banner comment instead);
- skips files that are empty apart from a Description line.

Ordering (`sort_files.py`): by integer part of the numeric filename prefix, then by path depth (root files before `os-specific/<os>/` files at the same number), then by the full float prefix (`30-` before `30.1-`), then alphabetically. Every file must have a `NN-` or `NN.N-` prefix. If two files share a basename, the later one in sort order is dropped from the output list (the script removes by name, which generally does nothing — verify the output if relying on overriding).

Prefix conventions (from README, may be stale): <10 base setup (zinit, mise), 10–19 zsh options/history/completion, 30–39 aliases/env/functions, 40–59 gitignored machine-local files, 60–79 late misc, 80–89 plugin loading, 90–99 prompt (p10k) and late-running things. Files named `*-local.zsh`, `[4-5][0-9]-*`, and `98.0-os-specific.zsh` are gitignored.

OS-specific overrides live in `os-specific/{mac,ubuntu,kali,parrot,manjaro,ish}/`; use the `NN.N-` prefix naming (e.g. `30.1-aliases.zsh`) to land right after the generic file with the same number.

## Notes

- When renaming a file, use `git mv` and keep its numeric prefix. The prefix sets the load order, so changing the name part doesn't affect it.
- Plugin management is **zinit** (set up in `01-init.zsh`; the `80-`–`83-` files hold its plugin/snippet loading). mise is bootstrapped/activated in `02-tool-management.zsh`.
- Because everything is concatenated into one file, files share a single shell scope: avoid top-level `local`/name clashes, and remember `$0`/`${(%):-%x}` refer to `~/.zshrc`, not the source file. Use `__ZSHRC_SOURCE_DIR` to reference this repo.
- `97-configure-p10k.zsh` is the generated Powerlevel10k config (~1.7k lines); change it via `p10k configure` rather than hand-editing broadly.
