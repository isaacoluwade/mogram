## Architecture diagrams (mogram)

Architecture diagrams in this repository are `mogram.yaml` files, checked and drawn by the
mogram program in the skill folder, run with Node and nothing else installed:
`node <skill folder>/bin/mogram.mjs <command>`. Below, `mogram` stands for that.

- Before you create or change a diagram, read the skill: `mogram skill` prints where its
  `SKILL.md` is. Follow it.
- Draw only what the repository establishes, and cite a source for it. When you are not sure of
  something, ask. When nobody can say, leave it out and say so in your reply.
- Never write coordinates. After every change run `mogram validate <file> --json` and fix what
  it reports, then `mogram render <file> --out <picture.png>` and look at the picture.
- When the code a diagram cites changes, `mogram check <file> --freshness` says so; after
  reviewing an update, `mogram reviewed <file>` records the commit it was checked at.
- `mogram capabilities --json` lists the commands, options and words this version reads.
