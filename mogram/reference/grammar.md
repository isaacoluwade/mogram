# The mogram.yaml format, in brief

What a first diagram needs. The command knows the rest: a key or a section it does not read is
an error that names the right word, so `mogram validate` is the fastest way to check a spelling.

## A whole file

```yaml
mogram: 1 # the format version
id: uploads # a stable name for the document
name: Photo uploads # the title
description: How an uploaded photo is stored and how its thumbnail is made.

sources: # where claims come from; each needs a path, a place in it, and a status
  upload: { path: api/upload.py, symbol: upload_photo, lines: 8-30, status: implemented }
  resize: { path: worker/resize.py, symbol: handle, lines: 5-41, status: implemented }
  deploy: { path: deploy/compose.yaml, section: services, status: declared }

containers: # groups: a boundary that means something
  thumbnails: { label: Thumbnail service, source: deploy }

components: # parts
  user: { type: user, label: User, external: true }
  api: { type: api, label: Upload API, source: upload }
  bucket: { type: storage, label: Photo bucket, external: true, source: upload }
  jobs: { type: queue, label: Resize jobs, in: thumbnails, source: upload }
  worker: { type: worker, label: Resize worker, in: thumbnails, source: resize }

connections: # lines: where from, where to, and what crosses
  send-photo: { from: user, to: api, kind: request, label: Upload photo, source: upload }
  store: { from: api, to: bucket, kind: write, label: Store original, source: upload }
  queue-resize: { from: api, to: jobs, kind: publish, label: Queue resize, source: upload }
  take: { from: jobs, to: worker, kind: deliver, label: Deliver job, source: resize }

views: # the first one is how the diagram opens
  overview: { collapsed: [thumbnails] }

stories:
  store-error:
    title: Is a resize queued when the original cannot be stored?
    answer: >-
      No. The API stops when the bucket refuses the write and answers 500. Nothing in this code
      retries the upload.
    steps:
      - name: upload
        send: send-photo
        say: The user uploads a photo.
      - name: store
        send: store
        say: The API writes the original to the bucket.
      - name: refused
        reply: { store: error }
        set: { store: failed }
        say: The bucket refuses the write. No resize job is queued.
      - name: respond
        reply: { send-photo: "500" }
        say: The user sees the upload fail.
```

## The rules that matter

- **Names** start with a letter and hold letters, digits, `-` and `_`. Parts, groups and lines
  share one set of names. Name a story after what happens in it (`order-placed`), so a link or
  a transcript says what it is. A `label:` is what people read;
  write it in the system's own words.
- **Sources.** `path` is from the repository's root: never absolute, never `..`. Say where in the
  file: `symbol`, `section` or `lines`. Parts, groups, lines and steps point at a source with
  `source: <id>` (or a list). A part the repository does not contain (a customer, another team's
  service) is `external: true` and needs no source.
- **Parts.** `type:` is an icon in one word (`type: queue`); the list is below. `in:` puts a part
  in a group. `subtitle:` adds a quieter second line (a version, what it runs).
- **Lines.** `from:` and `to:` name parts or groups. `kind:` says what crosses, from the table
  below. Two lines may join the same two parts when they are different things: a `request` and
  the `permit` that allows it.
- **Views.** `collapsed:` lists groups the view shows closed, as one part with a count. A reader
  opens and closes groups in place, and playing a story opens the groups its steps need.
- **Stories.** `send: <line>` is one pass along a line, the way it points. `reply: <line>` (or
  `reply: { <line>: <outcome> }`) is one pass back along a line an earlier step sent along,
  carrying a short word such as `accepted`, `201` or `error`. A step's `set` commits when its
  events land. A line can be named once in a step. `illustrative: true` says the order shown is
  one of several that could happen.
- **Set.** One word is enough: a state (`db: down`) or any other short word as a status
  (`db: committed`). Statuses and reply outcomes are single words with no spaces (`not-ok`,
  `event-failed`); the sentence belongs in `say:`. A line with the status `failed` is drawn as a failed interaction: it marks
  that line only, not the part at its end. Any other status shows only on a part (on a line it
  gets the warning `STATUS_NOT_SHOWN`), so put "unacknowledged" or "charged" on the part it
  describes.
- **Write steps in block style**, one key per line, as every example here does. Never `- { … }`
  on one line: a comma in its caption splits it, and `validate` stops you.
- **Groups.** `type:` on a container says what kind of boundary it is, from the list below
  (`region`, `network`, `cluster`…); left out, it is a plain `box`.
- **Quote any caption containing `,` `:` or `#`**: `say: "It fails: nothing retries."`.
- **Quote any text with ` #` in it**, anywhere: `title: "How does a push reach #deploys?"`.
  Unquoted, YAML reads the rest as a comment, so the title silently ends at "reach" and nothing
  warns you.
- **No coordinates, no styling.** mogram lays out and draws everything in one look: no `theme:`,
  colours, `step:` badges or legend wording. `layout:` is only for a pin a person asked for.
- **The review record** (`reviewed: { at: <commit> }`) is written by `mogram reviewed`, never by
  hand and never by guessing: it says which commit the diagram was checked against. Its optional
  `scope: [paths]` (default: the sources' paths) is what `mogram check --freshness` compares.

## Layers, tiers and several things at once

```yaml
mogram: 1
name: Checkout with monitoring

containers:
  edge: { type: tier, label: Edge }
  services: { type: tier, label: Application }

components:
  gateway: { type: gateway, label: Gateway, in: edge }
  checkout: { type: service, label: Checkout, in: services }
  stock: { type: service, label: Stock, in: services }
  payments: { type: payment, label: Payments, external: true }
  metrics: { type: monitor, label: Metrics }

connections:
  enter: { from: gateway, to: checkout, kind: request, label: Place order }
  reserve: { from: checkout, to: stock, kind: request, label: Reserve stock }
  charge: { from: checkout, to: payments, kind: request, label: Charge card }
  scrape: { from: metrics, to: checkout, kind: observe }

layers: # a concern a reader switches on and off in the legend
  monitoring: { label: Monitoring, members: [metrics, scrape], shown: false }

stories:
  order:
    title: What does placing an order call?
    answer: Stock and payments, at the same time. The order fails if either refuses.
    steps:
      - name: enter
        send: enter
        say: The gateway passes the order to checkout.
      - name: fan-out
        send: [reserve, charge]
        say: Checkout reserves stock and charges the card together.
      - name: refused
        reply: [{ reserve: accepted }, { charge: declined }]
        set: { charge: failed }
        say: The card is declined.
      - name: answer
        reply: { enter: "402" }
        pace: slow
        say: Checkout answers 402.
```

- A `tier` is a band, for a diagram where every part is in exactly one tier and the flow goes one
  way through them. Otherwise group by a boundary that means something.
- A layer's members leave the picture when it is off. Do not put something a story uses in a
  layer that starts off.
- `permit`, `depend` and `observe` lines never carry an event: a step cannot `send` along one.

## Choices, copies, and lines that appear

```yaml
mogram: 1
name: Payment retries
live: pay # the story Live mode repeats; false for none

components:
  shop: { type: api, label: Shop }
  gateway: { type: payment, label: Payment gateway, external: true }
  workers: { type: worker, label: Retry workers, scale: { min: 1, max: 4 } }

connections:
  charge: { from: shop, to: gateway, kind: request, label: Charge }
  # Not there when the diagram opens: a step brings it in.
  retry: { from: workers, to: gateway, kind: request, label: Retry charge, show: hidden }

stories:
  pay:
    title: What happens when a charge is declined?
    answer: The shop asks the person whether to try again. Nothing retries on its own.
    steps:
      - name: charge
        send: charge
        say: The shop charges the card.
      - name: declined
        reply: { charge: declined }
        say: "The gateway declines: the shop asks what to do." # quoted: it holds ": "
        choices:
          - label: Try again later
            play: later
  later:
    title: What does trying again later do?
    answer: A second worker starts and retries the charge once it is ready.
    steps:
      - name: start
        set: { workers: { copies: 2, ready: 1 }, retry: shown }
        say: A second worker starts.
      - name: retry
        send: retry
        set: { workers: { ready: 2 } }
        say: Both are ready, and one retries the charge.
```

- **`choices:`** on a step offers the reader a decision only a person takes, as
  `{ label, play }`: what the reader sees, and the story it plays. That story carries on from
  the step: it is never played from its start on its own.
- **`scale: { min, max }`** on a part lets a step set `copies:` and `ready:` ("two copies, one
  ready").
- **`show: hidden`** on a line or a part leaves it out until a step's `set` says `shown`: for
  something that only appears during the story.
- **`live:`** names the story Live mode repeats; `live: false` for none. Left out, the first
  story that sends something.

## Sharing outside: a restricted export

What must not leave in a copy shared outside goes in a layer, and a view switches it off:

```yaml
mogram: 1
name: Payments
components:
  shop: { type: api, label: Shop }
  vault: { type: vault, label: Key vault }
connections:
  sign: { from: shop, to: vault, kind: request, label: Sign }
layers:
  internal: { label: Internal, members: [vault], shown: false }
views:
  public: { title: For partners } # leaves "internal" off
```

`mogram export <file> --restricted public --format html --out public.html` (or `render`) writes
a file rebuilt from that view alone: what the view leaves out is not in it at all, with
everything inside it, every line that reaches it, every story that uses it,
every source only it cites, its card files, the other views and every comment. When something
kept would explain less than it says without it (a kept story offering a choice into one that
goes), nothing is written and the command says which. A plain export, and `--view`, carry the
whole file: a view there only chooses how it opens.

## What this version reads

<!-- generated from `mogram capabilities --json`: run node scripts/skill-reference.mjs -->
<!-- prettier-ignore-start -->

### Kinds of line

`kind:` on a connection says what crosses it.

| `kind` | Means | A step can `send` along it |
| --- | --- | --- |
| `request` | A call to a service that works out an answer. | yes |
| `response` | An answer sent back to a caller. | yes |
| `read` | Reads stored data: a database, a cache, a bucket. | yes |
| `write` | Changes stored data. | yes |
| `publish` | An asynchronous handoff; the sender does not wait. | yes |
| `deliver` | Hands a queued item to the part that processes it. | yes |
| `acknowledge` | Confirms an item was handled. | yes |
| `replicate` | Copies data to another store. | yes |
| `authenticate` | Checks who the caller is. | yes |
| `provision` | Creates or configures the other part. | yes |
| `depend` | Needs the other part to work. Nothing is shown crossing the line. | never |
| `permit` | A rule that allows traffic. It does not show that any traffic flows. | never |
| `observe` | Watches the other part: metrics, logs or health checks. | never |

### Evidence statuses

`status:` on a source says how the claim is established. There is no `unknown` and no `inferred`.

| `status` | Use it when |
| --- | --- |
| `implemented` | The code does this, in the place named. |
| `declared` | Configuration says this is intended. |
| `documented` | A runbook or design document describes this. |
| `proposed` | A design that is not built. |

### Keys

- Sections: `styles`, `sources`, `containers`, `components`, `shapes`, `groups`, `connections`, `views`, `layers`, `stories`, `layout`
- Settings, at the top of the file: `mogram`, `id`, `name`, `description`, `libraries`, `data`, `legend`, `picture`, `live`, `reviewed`, `arrangement`
- A part (under `components:`): `type`, `style`, `label`, `in`, `state`, `color`, `card`, `data`, `show`, `mark`, `on`, `along`, `cell`, `like`, `category`, `subtitle`, `external`, `source`, `scale`
- A group (under `containers:`): `type`, `style`, `label`, `in`, `state`, `rollup`, `color`, `card`, `icon`, `data`, `show`, `mark`, `layout`, `gap`, `columns`, `category`, `source`
- A line (under `connections:`): `from`, `to`, `label`, `direction`, `route`, `backup_for`, `failure`, `standby`, `card`, `data`, `show`, `kind`, `source`
- A source: `path`, `symbol`, `section`, `lines`, `revision`, `status`
- A view: `title`, `description`, `collapsed`, `layers`
- A layer: `label`, `members`, `shown`
- A story written as a map: `title`, `answer`, `steps`
- A step: `say`, `set`, `focus`, `zoom`, `hold`, `pace`, `name`, `rewind`, `choices`, `when`, `send`, `reply`, `illustrative`, `source`
- A line of a step's `set`: `state`, `flow`, `copies`, `show`, `label`, `tone`, `mark`, `in`, `on`, `cell`, `along`, `status`, `ready`
- Read in older files only, changing nothing (`validate` advises taking them out): `arrow_size`, `arrows`, `background`, `capacity`, `category`, `color`, `concept`, `controls`, `corners`, `deck`, `density`, `flow`, `grid`, `hit`, `intensity`, `jumps`, `line`, `link`, `motion`, `nodes`, `notes`, `opens`, `page`, `ports`, `queue`, `routing`, `scenes`, `script`, `share`, `size`, `speed`, `step`, `style`, `theme`, `tours`, `traffic`, `width`

### Words

- A part's `type:` in one word: `ai`, `analytics`, `api`, `backup`, `brackets`, `browser`, `building`, `cache`, `cart`, `cdn`, `chart`, `cloud`, `cluster`, `code`, `container`, `cpu`, `database`, `desktop`, `dns`, `document`, `email`, `event`, `file`, `firewall`, `folder`, `function`, `gateway`, `git`, `globe`, `gpu`, `identity`, `internet`, `iot`, `key`, `laptop`, `layers`, `load-balancer`, `lock`, `log`, `message`, `mobile-app`, `monitor`, `network`, `notification`, `payment`, `phone`, `queue`, `robot`, `router`, `scheduler`, `search`, `server`, `service`, `settings`, `shield`, `square`, `storage`, `stream`, `switch`, `tablet`, `tag`, `user`, `users`, `vault`, `warehouse`, `web-app`, `worker`
- A group's `type:`: `cloud`, `account`, `resource-group`, `region`, `availability-zone`, `network`, `subnet`, `public-subnet`, `private-subnet`, `security-group`, `scaling-group`, `on-premises`, `cluster`, `namespace`, `box`, `tier`
- A `state`: `healthy`, `active`, `scaling`, `degraded`, `overloaded`, `down`

<!-- prettier-ignore-end -->
<!-- end generated -->
