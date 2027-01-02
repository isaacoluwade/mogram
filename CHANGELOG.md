# Changelog

What changed in each release of mogram (https://github.com/isaacoluwade/mogram). Each release
on GitHub has `mogram.zip` attached: the skill folder, for an upload or a manual install. To
update an installed skill, run `npx skills update`, or install it again.

## 0.2.0 (2027-01-02)

Diagrams are arranged by a new engine and all share one look, so **an existing diagram will look
different** when you draw it again. Nothing in your files is rewritten.

**Layout.** mogram now tries many arrangements and keeps the one that reads best.

- Cards stand one even gap apart, across and down, and line up with the cards around them. A
  small diagram stays compact instead of stretching to fill the window.
- Opening or closing a group never moves one card past another, and going back shows exactly the
  picture you started from.
- Lines cross and bend less, leave a card separately so you can tell them apart, and keep off
  cards, group names and one another. Labels sit on straight runs.

**Deployment pictures.** A file that says `picture: deployment` shows where things live and the
ways in. Each question is a route with its own colour, named in the legend. `mogram arrange`
keeps the plan in the file (`arrangement:`), so a later edit or another version of mogram leaves
the picture as it was: what is new gets a place and nothing else moves. `--fresh` plans it again,
`--clear` takes it out, and `--check` exits 1 when the plan is missing or out of date. A new
example, `shop-platform`, is drawn from Terraform.

**Questions.** Choosing a question dims what is off its path, moves traffic along the path in
order, shows what each step changes, and gives the answer at once. The step-by-step walkthrough
is behind **Step through**. Live plays every route at once in a deployment picture, and waits
while the page is hidden.

**One look.** Every part is a card, and the page is dark or light, following the viewer, with a
switch. Red on a line always means a failure. A part with copies shows one small card for each.
A line a question uses is always drawn when the page opens, and a line that fails in a question
is marked there when there are four or fewer.

**The skill.** Your agent now uses mogram when you ask what the architecture is, or to be shown
how something works, without having to say "diagram". It is told to make the opening picture
answer what you asked.

**Checking.** `validate` warns when an answer is drawn as a second line instead of a `reply:`,
and when look-alike parts are repeated. It counts every crossing: an opening view of 15 parts or
fewer may cross once. PNG, JPEG, GIF and WebP images can be used.

**Security.** If you run mogram on repositories you don't control, update.

- `skill --install` could delete or replace files it had not written if the folder carried a
  planted marker. It now touches only files that still match what it wrote, and never follows a
  path or link out of the skill folder.
- An SVG icon in a project could make `render` read an image file from your disk into the
  picture. Every SVG from a project is now cleaned first.

**When you update**

- These are now read and ignored, each with an advisory saying what to take out: `theme:`,
  `nodes:`, hand-styled lines (`color:`, `line:`, `width:`, `arrows:` and the rest), `step:`
  badges, `page:`, `background:`, `grid:`, `scenes:`, `motion:`, `capacity:`, `traffic:`,
  `tours:`, `notes:`, `controls:`, `link:`, `opens:`, `deck:` and `concept:`.
- A few crowded diagrams that passed before can now be refused, or the other way round. Run
  `validate` after updating.

**Known limits.** Very busy diagrams can still have lines that bend twice or run close together,
and some pictures leave a corner empty. Reads and writes share one colour.

**Also in this release**

- `validate` warns (`TEXT_CUT_BY_COMMENT`) when an unquoted title, caption, label or note is cut
  short by a `#` that YAML reads as the start of a comment, and shows the line quoted.
- A status other than `failed` on a line now warns (`STATUS_NOT_SHOWN`): only `failed` is drawn
  on a line; put other statuses on the part they describe.
- Stories may be called `normal` or `decorations`.
- The skill's pages say to quote any text containing `#`, to keep statuses and outcomes to one
  word, and to write long steps one key per line, and show how to run the program from a shell
  function rather than a variable (zsh does not split variables).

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
