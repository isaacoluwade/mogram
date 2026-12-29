# mogram

Architecture diagrams your coding agent writes from your code, that a reader can explore and play.

![A mogram diagram of an order service, paused on the step where the mail provider fails](docs/orders.png)

## What it does

You ask your AI coding agent to explain part of your system. It reads the repository, writes a
`mogram.yaml` next to your code, checks and draws it with the program in the skill, and hands
you one HTML file that opens in any browser, offline.

- **Questions that play.** A reader picks a question ("What happens if the mail provider
  fails?") and watches the answer one event at a time, with a caption on each step saying why it
  matters.
- **Groups that open.** The diagram opens small. Groups open and close in place, so a newcomer
  sees the shape first and the detail on request.
- **Evidence for every claim.** Every part, line and step says where it was read (a file, a
  function, lines) and how it is known: in the code, in configuration, in a document, or only
  proposed.

The YAML stays in your repository, so the diagram is reviewed, diffed and kept current like code.

## Quick start

**Current version:** `0.1.0`. See the [changelog](CHANGELOG.md).

You need Node 20.19 or later for mogram itself, and an AI coding agent that can read files and
run commands.

### 1. Install

**With your agent.** Paste this to it:

```text
Install mogram for me by reading https://raw.githubusercontent.com/isaacoluwade/mogram/main/llms.txt
```

**Or without prompts**, with the cross-agent `skills` installer. Pass one agent, or repeat
`--agent` for several (`cursor`, `codex`, `claude-code`, `opencode`, `github-copilot`,
`devin`). `--copy` copies the skill instead of linking it:

```bash
npx -y skills@latest add isaacoluwade/mogram --skill mogram --agent claude-code --global --copy --yes
```

For every agent listed:

```bash
npx -y skills@latest add isaacoluwade/mogram --skill mogram --agent cursor --agent codex --agent claude-code --agent opencode --agent github-copilot --agent devin --global --copy --yes
```

Leave out `--global` to install into the current project only, so the skill is committed with
it and everyone on the project has the same version. On native Windows, install Devin in its own
command without `--global`.

The installer itself needs Node 22.20 or later, and it sends its own anonymous usage data unless
you set `DISABLE_TELEMETRY=1`. mogram sends nothing.

Then check it: `node <installed folder>/bin/mogram.mjs doctor` says whether this machine can
draw, and writes nothing.

### Stay updated

- **Get release notifications:** select **Watch → Custom → Releases** at the top of this
  repository. A star does not subscribe you to releases.
- **See what changed:** [release notes](https://github.com/isaacoluwade/mogram/releases) and
  the [changelog](CHANGELOG.md).
- **Update:** `npx skills update`, or install again with the command above.

mogram has no update checker and never contacts a server: you decide whether and when to update.
Diagrams written with an older version keep reading.

### 2. Your first diagram

Ask your agent, in your project:

> Use Mogram to explain how orders and receipts work for an engineer joining the team. Find the
> evidence in this repository. Show the normal path and what happens if an external service
> fails. Make the result understandable without me presenting it.

Name your own part of the system. You get back:

- `docs/architecture/mogram.yaml`, the diagram's source;
- an HTML file beside it to open, and `mogram.svg`, a still picture for pull requests;
- a reply saying which questions the diagram answers, the files it read, what it left out and
  why, and which checks it ran.

## Installation options

Each release on [GitHub Releases](https://github.com/isaacoluwade/mogram/releases) has
`mogram.zip` attached: the skill folder, for an upload or a manual install (unzip it into the
skills folder below).

| Agent               | Install location or method                                                                                                                                                                                              | What works                           |
| ------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------ |
| **Claude Code**     | `~/.claude/skills/` or `.claude/skills/`; or the plugin: `/plugin marketplace add isaacoluwade/mogram`, then `/plugin install mogram@mogram`                                                                            | Everything                           |
| **Codex**           | `~/.agents/skills/` or `.agents/skills/`. From Codex 0.176 skill descriptions are left out by default: ask for it with `$mogram`, or set `omit_skill_descriptions = false` under `[features]` in `~/.codex/config.toml` | Everything                           |
| **OpenCode**        | `~/.config/opencode/skills/`, `.opencode/skills/` or `.agents/skills/`                                                                                                                                                  | Everything                           |
| **GitHub Copilot**  | The CLI and VS Code read `~/.agents/skills/` and `.github/skills/`                                                                                                                                                      | Everything                           |
| **Cursor**          | `~/.agents/skills/` or `~/.cursor/skills/`                                                                                                                                                                              | Everything                           |
| **Devin**           | The `skills` installer with `--agent devin`                                                                                                                                                                             | Everything                           |
| **Claude.ai**       | Upload `mogram.zip` from the latest release in its Skills settings                                                                                                                                                      | Depends on Node being in the sandbox |
| **Any other agent** | Unzip `mogram.zip` anywhere and run `node mogram/bin/mogram.mjs skill --agents-md >> AGENTS.md` in your project                                                                                                         | Everything, if it reads `AGENTS.md`  |

## Using it by hand

`mogram` below is the program in the folder you installed, for example:

```sh
alias mogram='node ~/.claude/skills/mogram/bin/mogram.mjs'   # or ~/.agents/skills/mogram, …
```

Try it on an example first: `mogram validate ~/.claude/skills/mogram/examples/orders`. Then, on
your own diagram:

```sh
mogram doctor                                        # can this machine draw? writes nothing
mogram validate docs/architecture/mogram.yaml        # is it right? code, place and fix for each problem
mogram render docs/architecture/mogram.yaml --out overview.png
mogram render docs/architecture/mogram.yaml --story <name> --step <name> --out step.png
mogram export docs/architecture/mogram.yaml --format html --out docs/architecture/diagram.html --beside
mogram preview docs/architecture/mogram.yaml         # serves it on this machine; reloads on save
mogram capabilities                                  # every command, option and word
```

[`mogram/examples/`](mogram/examples/) has complete diagrams, with the files they cite, to read
and to try these on. The format is explained in
[`mogram/reference/grammar.md`](mogram/reference/grammar.md).

## Keeping diagrams current

1. Once someone has checked a diagram against the code, record it:
   `mogram reviewed docs/architecture/mogram.yaml`. This writes the commit into the file.
2. Later, `mogram check docs/architecture/mogram.yaml --freshness` says whether anything the
   diagram rests on has changed since (`--strict` fails a pipeline when it has).
3. Ask your agent: "Update the existing diagram for the changes on this branch. Preserve my
   wording, layout and styling wherever still accurate." It edits the file in place and keeps
   your names, labels, comments and notes.
4. `mogram diff --since <commit> docs/architecture/mogram.yaml` shows what changed by meaning
   (parts, lines, stories, wording), with renames shown as renames.

## Sharing

- **The HTML file** is the whole thing: send it or host it anywhere static. It needs no server
  and no network.
- **The SVG beside the YAML** (`--beside`) shows the picture in a README, and its change in a
  pull request.
- **A restricted copy** leaves out what must not leave: put it in a layer that a view switches
  off, then `mogram export <file> --format html --out public.html --restricted <view>`. It is not
  hidden in the file: it is not there.

## What it never does

- **Draw what nobody confirmed.** There is no "unknown" in a diagram. When something the
  question depends on is not in the repository (how a queue retries, a timeout set elsewhere), the
  agent asks you. When nobody can answer, it leaves it out of the diagram and tells you what it
  left out and why.
- **Upload anything.** The program makes no network requests, and has no update checker.
- **Need an account, a server, or the network** to make or read a diagram.

## Licence and trademarks

Apache-2.0: see [LICENSE](LICENSE). Bundled fonts, icons and libraries keep their own licences,
and provider names and logos belong to their owners: see [NOTICE](NOTICE). The skill folder
carries the same two files, so a copy of it alone keeps them.

## Issues and feedback

Open an issue at
[github.com/isaacoluwade/mogram/issues](https://github.com/isaacoluwade/mogram/issues). A
diagram that came out wrong is most useful with its `mogram.yaml`, the prompt you gave, and what
`mogram validate` said.
