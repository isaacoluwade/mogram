# Updating a diagram after the code changed

An update is a narrow edit to the file that exists, never a new file. A reviewer should see a
small diff that says what changed in the system and nothing else.

Check which of these this version has: `mogram capabilities --json` lists `diff`, `check` and
`reviewed` under `commands` with `"available": true`. Where one is missing, use git as said.

## 1. Read what is there

- Read the whole `mogram.yaml` (and any other `*.mogram.yaml` in its folder): names, sources,
  stories, comments, `layout:` pins, and the `reviewed:` record if there is one.
- Treat everything a person wrote as theirs: comments, pins, labels, captions, answers, a
  `theme:` or styling in an old file. Keep it wherever it is still true.

## 2. Find what changed

- **Freshness, if available:** `mogram check <file> --freshness` compares the diagram's scope
  with the commit it was last reviewed at. It says `no-scoped-changes`, `review-suggested`,
  `unknown` (nothing to compare with) or `mixed`, and lists changed paths with the parts, lines
  and stories that rest on each. It never writes.
- **With git:** `git diff <reviewed commit> -- <the sources' paths>` and `git status` for new or
  uncommitted files. For a branch review, compare with the branch's base and say which baseline
  you used.
- No baseline at all: re-read the whole scope as if new, and say so in your reply.
- Never switch branch, stash, reset or discard anything to make a comparison.

## 3. Re-trace what changed

Follow every changed path again, end to end, as in [discovery](discovery.md#4-trace-one-real-path-end-to-end-first),
including the failure branch. Re-check the outcome of affected stories even when no part
changed: a reordered commit or a swallowed error changes the answer, not the topology.

## 4. Edit narrowly

- **A deployment picture keeps its floor plan** (`arrangement:`, written by `mogram arrange`).
  Leave it alone while you edit: what you add gets a place and nothing else moves. When
  `validate` warns `ARRANGEMENT_STALE` or `mogram arrange <file> --check` exits 1, look at the
  picture, then run `mogram arrange <file>` to keep the new one. Run `mogram arrange <file>
--fresh` only when a person asks for a new composition.

- **Keep names.** A part, line or story that still means the same thing keeps its name, even if
  its label, group or source changes. Identity is the name: renaming it makes the diff show a
  remove and an add.
- **Change in place.** A new label is a `label:` edit. A part that moved into a group gets an
  `in:`. A line whose end moved keeps its name if it is still the same action.
- **Add** what the code now does, with readable new names and sources.
- **Remove** only what the code no longer does. A part managed outside the repository (a
  provider, a queue's configuration) stays unless something shows it is gone.
- **Sources:** move `lines:` and `symbol:` to where the code now is; add sources for new
  evidence; remove sources nothing names.
- A sentence a person wrote that the code now makes false: correct it and list it in your reply
  as needing their look. If you cannot tell whether it is still true, ask.
- Do not reformat, reorder or re-quote lines you did not need to change.

## 5. Update the stories

- Every story that sends or replies along a changed line, or sets a changed part, is affected.
  Replay it against the new code: steps, outcomes, captions and `answer:`.
- New behaviour that answers a question gets a story; a story whose behaviour is gone is removed,
  and your reply says so.
- Same rules as a new diagram: [stories](stories.md). No guesses.

## 6. Check, compare, record

1. Run the checks in [validation](validation.md) and look at the pictures.
2. **Compare, if available:** `mogram diff --since <reviewed commit> <file>` (or
   `mogram diff <revision>:<path> <path>`). It groups changes as topology, behaviour,
   explanation, presentation and provenance, tells renames from removals, and names the stories
   each change touches. Read it: every change should be one you meant. Put its summary in your
   reply.
3. **Record the review, if available:** `mogram reviewed <file>` writes the commit the diagram
   was checked at into the file, and from then on `check --freshness` compares with it. Run it
   only when the review is complete: you checked every claim against the code and your reply
   lists nothing for a person to look at. When it does list something (a sentence of theirs you
   changed, a contradiction, a claim nobody could confirm), leave the record as it is and tell
   them to run `mogram reviewed` once they have looked. It refuses while files in its scope have
   uncommitted changes (`REVIEW_DIRTY`): say so; use `--allow-dirty` only when they ask. Never
   record a review you did not do.

## 7. A second run changes nothing

Run the same update again on unchanged code: you should find nothing to edit, and
`mogram diff` (or `git diff`) should show no change. If it does, you are rewriting rather than
updating: undo that.

## The update reply

Add to the reply in [validation](validation.md#the-reply):

- the baseline you compared against (the reviewed commit, the branch base, or none);
- what changed in the system, in a sentence, then the `diff` summary;
- what you kept (names, wording, pins) and what you changed that a person wrote;
- what needs a human look: a contradiction, a claim nobody could confirm, a review not recorded.
