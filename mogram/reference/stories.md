# Stories: questions and steps

A story answers one question by playing it, one event at a time. In the file they are
`stories:`; the reader sees them as **questions**, listed by their `title:`. Nothing in the
picture moves unless a step names it.

## Choosing the questions

- Ask what a newcomer would actually ask, in their words: "Is the card charged before the order
  is saved?", "What does the user see when the card is declined?". Not "Checkout flow".
- The normal path first. Then at least one failure that matters, wherever the code shows what
  happens on failure (an `except`, an error return, a test of the failure case).
- One question per story, asked about the system ("Is the order saved before…"), not as the
  end user ("Is my order…"). Two to four stories is usual.
- The first story with events is what the reader's Live mode repeats (`live:` names another).

## Steps

A step is one consequential thing, with a `name:` and a caption (`say:`).

| Key                            | What it does                                                                            |
| ------------------------------ | --------------------------------------------------------------------------------------- |
| `send: <line>`                 | One pass along the line, the way it points.                                             |
| `reply: { <line>: <outcome> }` | One pass back along a line an earlier step sent along, carrying a short outcome word.   |
| `set: { <thing>: <word> }`     | A status that stays: `{ db: committed }`, `{ charge: failed }`, a state such as `down`. |
| `illustrative: true`           | The order shown is one of several that could happen.                                    |
| `source: <id>`                 | The evidence for this step, when it differs from its line's.                            |

- **One thing per step.** Events in one step travel together: `send: [a, b]` only for things
  that really happen at the same time.
- **Every step changes something** the reader can see: an event, or a status that was not
  already true. Do not add a step that re-sets a status that already holds to restate a point;
  say it in the caption of the step where it happens, or in the `answer:`.
- **Outcomes are the code's words**: `"201"`, `accepted`, `error`, `declined`. Quote numbers.
- **A status word** is any short word (`committed`, `writable`). One that is a letter or two
  from a built-in word warns (`saved` is near `faded`): write it as `db: { status: saved }`.
- **Write steps in block style** (one key per line), and **quote any caption containing `,`
  `:` or `#`** (`say: "Five run, three are ready."`). A title or caption with ` #` in it (a
  Slack channel, an issue number) needs quotes even on a line of its own: YAML drops everything
  from ` #` on, without a warning.
- **Failures mark the line, not the part.** A failed call is `reply: { charge: error }` with
  `set: { charge: failed }`: the provider is not down, one call failed. Set a part `down` only
  when the part itself is unavailable (an outage). `failed` is the only status a line shows; any
  other word (`unacknowledged`, `charged`) is drawn only on a part, so set it on the part it
  describes.
- **`illustrative: true`** where independent things could interleave: a worker that may pick up
  a job before or after the API answers.

## Captions say why it matters

| Weak (what moves)              | Strong (why it matters)                                     |
| ------------------------------ | ----------------------------------------------------------- |
| An arrow goes to the database. | Only now, after the charge, is the order saved.             |
| The provider replies.          | The provider declines the card. Nothing has been saved yet. |
| The API returns 402.           | The user sees "declined" and can try another card.          |

One or two short sentences. Present tense. Name the consequence the reader would otherwise miss.

## The answer

`answer:` answers the `title:` in one or two sentences, directly: start with "Yes", "No", or the
fact asked for. It is shown after the last step.

## A whole example

```yaml
mogram: 1
id: checkout
name: Checkout
description: How the checkout API charges a card and saves the order.

sources:
  pay: { path: checkout/api.py, symbol: pay, lines: 12-40, status: implemented }
  pay-test: { path: tests/test_pay.py, symbol: test_declined, status: implemented }
  provider: { path: docs/payments.md, section: Provider, status: documented }

components:
  browser: { type: browser, label: Browser, external: true }
  api: { type: api, label: Checkout API, source: pay }
  payments: { type: payment, label: Card provider, external: true, source: provider }
  db: { type: database, label: Orders, source: pay }

connections:
  checkout: { from: browser, to: api, kind: request, label: Pay, source: pay }
  charge: { from: api, to: payments, kind: request, label: Charge card, source: pay }
  save: { from: api, to: db, kind: write, label: Save order, source: pay }

stories:
  paid:
    title: Is the card charged before the order is saved?
    answer: >-
      Yes. The API waits for the provider to accept the charge, then saves the order, then
      answers 201.
    steps:
      - name: pay
        send: checkout
        say: The browser submits the basket.
      - name: charge
        send: charge
        say: The API asks the provider to charge the card and waits.
      - name: accepted
        reply: { charge: accepted }
        say: The charge is accepted. Nothing is saved yet.
      - name: save
        send: save
        set: { db: committed }
        say: Only now is the order saved.
      - name: answer
        reply: { checkout: "201" }
        say: The browser sees the order confirmed.
  declined:
    title: What happens when the card is declined?
    answer: >-
      Nothing is saved and the browser gets 402. Nothing in this code retries the charge.
    steps:
      - name: pay
        send: checkout
        say: The browser submits the basket.
      - name: charge
        send: charge
        say: The API asks the provider to charge the card.
      - name: declined
        reply: { charge: declined }
        set: { charge: failed }
        source: pay-test
        say: The provider declines. The API stops before saving anything.
      - name: answer
        reply: { checkout: "402" }
        say: The browser gets 402 and can try another card.
```

## Never invent

- No latency, timeout, retry count, rate or outcome the repository does not state. `hold:` and
  `pace: slow` are for reading time, never for system time.
- No retries, redeliveries or recovery steps unless code or a document establishes them. If the
  question needs them and nobody can confirm them, leave them out and state the limit as a fact:
  "Nothing in this code retries the charge." "How often the queue redelivers is set outside this
  repository." Never "unknown". See [discovery](discovery.md#9-when-nobody-can-answer).
- No story that follows a path the code does not take, even "for illustration".

## Decisions a person takes: choices

When the path depends on a human decision (an operator confirms a failover), stop at that step
with `choices:`. Nothing takes the decision for them; the reader picks, and the chosen story
plays on from there (it is not listed as a question of its own). Write it as
`choices: [{ label: The operator confirms promotion, play: promotion }]`, where `promotion` is
another story. Copy the shape from [two-region](../examples/two-region/mogram.yaml).

## Copies and readiness

For scaling, give the part `scale: { min, max }` from its configuration and set
`{ web: { copies: 5, ready: 3 } }` in a step: five running, three ready. Copy the shape from
[scaling](../examples/scaling/mogram.yaml).

## Lines that appear only during a story

A line that exists only after a change (a replica rebuilt the other way) is written with
`show: hidden`, and the step that brings it in sets it `shown`. See the recovery story in
[two-region](../examples/two-region/mogram.yaml).
