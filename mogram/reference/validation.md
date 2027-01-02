# Validation: check, look, repair, reply

A file that parses is not a diagram that teaches. Check it, look at it, then review it as a
reader would.

## The commands, in order

`F` is your file, `T` a temporary folder outside the repository for pictures you only look at.
Make a new `T` for each round of pictures rather than emptying the last one: deleting folders is
the step a cautious shell refuses.

| Step | Command                                                                 | What you get                                                                                                   |
| ---- | ----------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------- |
| 0    | `mogram capabilities --json`                                            | Once: commands, options, words and codes this version has                                                      |
| 1    | `mogram validate F`                                                     | Every problem with the file, and the quality gate: code, place, message, fix                                   |
| 2    | `mogram inspect F` and `mogram inspect F --full`                        | What the opening view and the full picture show; geometry findings; parts with no evidence; each story's steps |
| 3    | `mogram render F --out T/overview.png` and `--full --out T/full.png`    | The picture as the reader first sees it, and with every group open                                             |
| 4    | `mogram storyboard F --story <name> --out T/<name>`                     | One picture per step and `manifest.json` (step, caption, events, times)                                        |
| 5    | `mogram export F --format html --out <F's folder>/<name>.html --beside` | The reader, one offline file; `--beside` also keeps `mogram.svg` next to F for pull requests                   |

`mogram render F --story <name> --step <name or number> --out T/x.png` draws a single step.
`mogram preview F` serves the reader on this machine for a person to watch while you edit.

## Results

- Without `--json`, `validate` and `inspect` print a summary meant to be read: each diagnostic
  with its place and fix, then for `inspect` the parts, lines, pins, what has no evidence, the
  geometry findings and each story's length. Read that; there is no need to write a filter.
- `--json`, for a script that needs a field, writes one object to standard output:
  `schemaVersion`, `command`, `ok`, `diagnostics`, `artifacts` (the files written), and the
  command's own fields; `inspect --json` also lists each story's events. Progress goes
  to standard error.
- Exit **0**: it worked (warnings and advisories included). **1**: the file is invalid or a check
  failed. **2**: the command could not run (a wrong option, a missing file, something this
  version does not have yet: `NOT_AVAILABLE`).
- A diagnostic has `severity` (`error`, `warning`, `advisory`), a `code`, `file`, `line`, a
  `path` into the file (`stories.declined.steps[2].reply`), the `subject` it is about, a
  `message` and usually a `hint`. Every code and its meaning: `capabilities --json`, `codes`.

## The repair loop

`validate` runs the quality gate on the opening view and on the view each story opens. When it
fails, it prints "What to fix before this diagram can be exported", most impact first, and
`render`, `export`, `storyboard` and `preview` refuse to write (exit 1). There is no option to
go past it. **Fix the first finding, run `validate` again, repeat**: one fix (closing a group,
moving a line into a layer) often clears several findings. The limits are in
[composition](composition.md#what-a-good-first-diagram-looks-like).

1. Read the code and the hint. The hint usually names the fix (`Rename it to "send"`).
2. Fix the most serious problem first: errors, then warnings, then advisories. One cause often
   explains several messages.
3. Run `validate` again. Repeat. A crossing warning is not "still readable": fix it by closing
   a group, moving a line into a layer, or merging two parts that play one role. A covered
   label is fixed by shortening it or by showing less around it, never by deleting the label:
   a line with no words says nothing.
4. **The same failure twice:** stop repeating the fix. Re-read the format in
   [grammar](grammar.md), compare with an example, or change the approach (split a step, choose
   another line). If still stuck, report the concrete blocker.
5. **Never** delete true architecture, set a status you cannot support, mark something
   `external` to silence evidence advice, or invent a line to make a step valid.

| Code                                              | Usually means, and the fix                                                                                                                                                            |
| ------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `YAML_SYNTAX`                                     | Indentation, or a `: ` inside an unquoted caption. Quote the caption.                                                                                                                 |
| `UNKNOWN_KEY`, `UNKNOWN_SECTION`                  | A word from another notation (`flow`, `caption`, `scenarios`): use the word the hint names. A "key" that is half a sentence: a comma in an unquoted caption inside `{ … }`; quote it. |
| `UNRESOLVED_REFERENCE`                            | A misspelt name, or a step name where a line name belongs.                                                                                                                            |
| `EVIDENCE_STATUS`                                 | `unknown` or `inferred`. Find the evidence, ask, or leave the claim out.                                                                                                              |
| `EVIDENCE_UNRESOLVED`, `EVIDENCE_INCOMPLETE`      | Add the source under `sources:`, with `symbol`, `section` or `lines`.                                                                                                                 |
| `EVIDENCE_MISSING` (advisory)                     | A part or line names no source. Add one; if nothing establishes it, it should not be drawn.                                                                                           |
| `SOURCE_NOT_FOUND` (advisory)                     | The path is not from the repository's root, or the file is not there.                                                                                                                 |
| `UNSUPPORTED_EVENT`                               | A step sends along `permit`, `depend` or `observe`. Send along the line the traffic really takes.                                                                                     |
| `REPLY_WITHOUT_SEND` (warning)                    | Add the `send:` step before the reply, or reply along the right line.                                                                                                                 |
| `CONTRADICTORY_ACTION`                            | One step sends twice, or sends and replies, on one line. Split it into two steps.                                                                                                     |
| `HIDDEN_TARGET`                                   | A story uses a member of a layer that starts off. Take it out of the layer.                                                                                                           |
| `STATUS_NEAR_PRESET` (warning)                    | A status word looks like a typo. Fix it, or write `{ status: <word> }`.                                                                                                               |
| `LINT_UNCONNECTED` (advisory)                     | Connect the part to what uses it, or remove it if no question needs it.                                                                                                               |
| `LINT_REPLY_AS_LINE` (warning)                    | An answer drawn as a second line. Take the line out and say it in the step: `reply: { <line>: <outcome> }`. Keep it only if it is a call of its own.                                  |
| `LINT_REPEATED_PARTS` (warning)                   | The same card three times or more. Fold them into one card, or one group that opens closed, unless a question is about one of them.                                                   |
| `GEOMETRY_CLIPPED_TEXT`, `GEOMETRY_COVERED_LABEL` | Shorten the label (detail goes in `subtitle:`) or close a group. Do not pin or resize, whatever the hint offers.                                                                      |
| `GEOMETRY_OVERLAP`, `GEOMETRY_LINE_THROUGH_PART`  | Fewer parts open at once: close a group, move a concern into a layer. Report it if it stays.                                                                                          |

## Look at the pictures

If you can see images, open `overview.png`, `full.png`, and for each story its first step, the
step it turns on (the failure, the decision) and its last. Check:

- the main path reads in one direction, and you can tell what each line carries from its label
  and pattern without the story;
- no label sits on a part or another label, none is cut short, and no line label you need is
  missing (a line label that does not fit can be left out of the picture silently);
- nothing important is tiny or lost in a corner; the opening view has four to eight things;
- in the failure step the failed line is marked and the parts are not shown as down unless they
  are;
- the storyboard's `manifest.json` has the events you meant, in the order you meant.

If you cannot see images, use `inspect --json` (boxes, findings, events) and say in your reply
that visual inspection is outstanding.

## Self-review

Before replying, answer each honestly; fix what you can:

1. Does the diagram answer the question that was asked?
2. Can each arrow's direction and kind be read without playing a story?
3. Does every failure story end with a clear outcome in its `answer:`?
4. Is every claim supported by a source you read, and is anything drawn that nobody confirmed?
5. Is the first frame legible on its own?
6. Can the user open the result (the HTML path exists, the export exited 0)?

## The reply

Keep it short. Include:

- **Open:** the path to the HTML file (and the YAML, and `mogram.svg` if written).
- **Answers:** the questions, as the reader sees them.
- **Scope and sources:** what you covered, and the files you read.
- **Left out:** each thing not drawn that bears on the questions or that a reader would
  otherwise assume (a retry, a rollback, a second path), why (nothing establishes it, or it was
  contradicted), and what would settle it. Not a list of every fact the code does not mention.
  Contradictions you found, and which side the diagram follows.
- **Asked:** what you asked and what you were told, if anything.
- **Checks:** each command you ran and its result ("validate: 0 errors, 1 advisory, explained
  below"; "pictures rendered and looked at" or "rendered, not looked at"). Never write
  "verified" for something that only parsed.
