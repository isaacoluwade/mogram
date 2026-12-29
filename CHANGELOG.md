# Changelog

What changed in each release of mogram (https://github.com/isaacoluwade/mogram). Each release
on GitHub has `mogram.zip` attached: the skill folder, for an upload or a manual install. To
update an installed skill, run `npx skills update`, or install it again.

## 0.1.0 (2026-12-29)

The first release.

**Writing a diagram.** A coding agent with this folder reads a repository and writes one
`mogram.yaml`: the parts of a system, the lines between them and what crosses each, the evidence
for every claim, and stories that answer a reader's questions step by step. It writes no
coordinates, theme or legend wording: mogram arranges and draws everything. When something is
not established, the agent asks, or leaves it out and says so; a diagram never says "unknown".

**The program** (`node bin/mogram.mjs`, Node 20.19 or later, nothing else installed):

- `validate` checks a file and says where each problem is and what to write instead, including
  geometry checks (labels cut short or covered, lines through parts).
- `render` draws a PNG or SVG, at rest or at a step of a story; `storyboard` draws every step of
  a story with a manifest of captions and events; `inspect` lists what a picture shows.
- `export` writes one self-contained HTML file that opens offline and fetches nothing; `--beside`
  also writes the SVG next to the YAML for pull requests; `--restricted <view>` leaves out what
  a view leaves out, from the file itself.
- `preview` serves the same page on this machine and reloads it when the file changes.
- `reviewed` records the commit a diagram was checked against; `check --freshness` says whether
  anything it rests on changed since; `diff` shows what changed by meaning (topology, behaviour,
  explanation, presentation, provenance), with renames.
- `doctor` checks Node and the program's own files and draws a small diagram as SVG, PNG and a
  page in memory, writing nothing: whether this machine is ready.
- `skill` says where the skill is and how to install it, copies it (`--install`), or prints a
  snippet for an agent with no skill loader (`--agents-md`); `capabilities --json` lists every
  command, option, word and diagnostic code.

**Installing.** The skill is the `mogram/` folder of this repository. Install it with the
`skills` installer (`npx -y skills@latest add isaacoluwade/mogram --skill mogram --agent <agent>`)
for Claude Code, Codex, Cursor, OpenCode, GitHub Copilot or Devin, by asking your agent to read
`llms.txt`, as a Claude Code plugin (`/plugin marketplace add isaacoluwade/mogram`), or from
`mogram.zip`.

**Reading a diagram.** The exported page lists the questions a diagram answers; each plays one
event at a time with a caption, its evidence and the answer. Groups open and close in place, the
inspector shows what a part or line does and where that is established, the legend is drawn from
what is shown, and there are layers, search, a transcript, keyboard use, a screen-reader index,
reduced motion and phone layouts.

**Examples.** `examples/` holds an HTTP app, an order service (and the same service before a
change), a two-region failover runbook, autoscaling, and a multi-AZ AWS deployment.

Known limits: the animated comparison of two versions is not in this release; touch pinch and a
real screen reader have not been exercised.
