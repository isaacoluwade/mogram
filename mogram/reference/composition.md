# Composition: what to show

Every visible thing must help answer the diagram's questions. Mogram places, routes and styles
everything; your choices are what is in the picture, how it is grouped, and what it is called.

## What a good first diagram looks like

A reader understands the first view at a glance: the main path, left to right, with nothing
crossing it. `validate` holds every diagram to hard limits, on the opening view and on the view
each story opens, and nothing is drawn or exported until they are met:

<!-- generated from `mogram capabilities --json`: run node scripts/skill-reference.mjs -->
<!-- prettier-ignore-start -->

- **Things in a view**: at most 30 parts and closed groups; past 24, `validate` advises folding some into a group.
- **Closed groups in the opening view**: at most 4. Open on the parts that carry the main path, not on a wall of folders.
- **Lines in a view**: at most 36 drawn (one per pair of things); past 24, it advises moving some into a layer.
- **Words**: the diagram's `name:` and each question at most 60 characters; `description:` one sentence of at most 160; a part's label at most 28; a line's label at most 24.
- **Questions**: at most 8 stories a reader is offered.
- **Size**: at most 25 parts directly inside one group, and 40 parts in one file: past that, split the diagram.

And the picture, fitted into the reader's window:

- **Crossings**: at most 2 lines crossing in the view the diagram opens with (none is the aim).
- …and in a view a story opens, which shows more, at most 3 times that many.
- **Borders**: no line runs along a part's or a group's border for more than 8 px.
- **Shared corridors**: no two unrelated lines run on top of each other for more than 8 px.
- **Roundabout routes**: no line more than 80 px longer than the straight way between its ends.
- **Bends**: at most one line in 5 bends twice or more.
- **Small views**: a view of at most 10 parts has no crossing at all.
- …and a view of at most 15 parts has at most one, where mogram can arrange it so.
- **Line ends**: at least 24 px between two line ends on one side of a part.
- **Room from borders**: a line keeps 16 px from a group's border
- …where it runs beside the border for more than 48 px.
- **Room between lines**: at least 12 px between two lines' tracks
- …where they run side by side for more than 24 px.
- **Pairs**: two lines nearer than 32 px side by side read as a pair
- …when they run together for 64 px or more.
- **Strangers' borders**: a line keeps 24 px from a border it does not cross.
- **One axis**: two lines nearer than 6 px on one axis, end to end, read as one line
- …when the gap between them is at most 96 px.
- **Detours**: no line goes more than 2 times its shortest way round
- …and more than 200 px longer than that.
- **On the page**: no line goes more than 32 px past everything else drawn.
- **Legible at fit**: a line's label at least 9 px once the drawing fits the window
- …and a part's name at least 11 px.
- …and in a view a story opens, no words smaller than 8 px (smaller than the above is advised against).
- **The window**: 1440 × 900 px, as a laptop shows the page
- …less the reader's own bars (64 px above, 64 below, 16 at each side).

<!-- prettier-ignore-end -->
<!-- end generated -->

How to stay inside them:

- **The main path first.** Draw the path the question is about, end to end, before anything
  else. Everything else earns its place by being on that path or by changing what happens on it.
- **A flow or failure question opens on its flow.** The opening view shows the participants of
  that flow in order and the point where it fails, not folded away.
- **Two different lines in a failure, and only one is yours to mark:**
  - **The call that fails** (the request that times out, the publish that is rejected) is an
    everyday line. Do not mark it. Say it fails in a story (`reply: { charge: error }` with
    `set: { charge: failed }`), and mogram marks where the story fails in the opening view,
    when four lines or fewer fail. Above that each question shows its own.
  - **The path taken afterwards** (a dead letter, a fallback, a denial) carries traffic only
    when something has gone wrong: that one is `failure: true`, below.
- **Never add lines to show a recovery's actions.** A runbook's steps (promote the replica,
  repoint the app) are story steps on lines the picture already has, with `set:` on the parts
  they change. Aim for no more lines than parts in the opening view.
- **Lines that carry traffic only sometimes** are marked, so the reader sees at rest which lines
  are the everyday path:
  - `failure: true` for a line used when something goes wrong: a dead letter, a fallback on
    error, a denial, a rejection. For example
    `give-up: { from: jobs, to: dead-letters, kind: publish, label: Give up, failure: true }`.
  - `standby: true` for a route used only after a switch-over: a backup circuit, a disaster
    recovery path. For example
    `dr-reads: { from: api, to: db-west, kind: read, label: After failover, standby: true }`.
- **When you trim, keep what the question turns on.** Leaving parts out to stay readable is
  right; leaving out the part the answer depends on (the flag a guard switches off, the queue a
  retry goes back to) is not. A feature flag or switch that decides where traffic goes is on the
  main path: draw it as a part, not only as words in a caption.
- **One card per role.** Three instances of a gateway, or a chain of delay queues a retry walks
  through, are one card or one group that starts closed: a story opens it when the steps matter.
  A hook, plugin point or callback is a line or a step, not a card of its own, unless the
  question is about it. In a deployment picture too: three functions behind one API, or the
  alarms on them, are one card or one closed group, not a row of look-alike cards.
- **One question per view.** When delivery and presence (or build and deploy) each need parts
  the other doesn't, give each its own view or diagram. One view carrying both draws every line
  of both, and neither path reads.
- **Keep the boundaries the code has.** A diagram of more than about 12 parts needs the
  boundaries that hold them (a cluster, a VPC, a service's own folder); a flat wall of cards
  reads as chaos.
- **One line per pair.** The answer to a request comes back on the same line, as a `reply:` in a
  story step, never as a second line. Two lines between the same two things are merged into one
  in the picture; give them one line with the kind that matters.
- **Dependencies and controls in a layer.** `depend`, `permit`, `observe` and `provision` lines
  are drawn in a layer that starts off, except one a story sends along: that line is part of an
  answer, so the opening view draws it. If the answer is a promotion, a DNS change or a scale-up,
  send along it in the story and it will be there; only `provision` of these can carry a step.
- **Open on the main path, not on folders.** The first view shows the parts that carry the main
  path, not a wall of folders: at most four closed groups. A group that holds the main path starts
  open; groups beside it start closed.
- **The opening view answers what was asked.** Read the request again and look at the picture
  before anything is played. Every place a job can stop is a line or a part there, not one
  sentence in a story; the step that decides (promote, refuse, retry, by hand) is drawn; and
  what the person asked to tell apart (planned from live, automatic from manual) starts open
  and is named so in its label. A closed group never holds the answer.
- **Group to stay under the budget.** Put what belongs together in a group that starts closed;
  the reader opens it in place, and a story opens the groups its steps need by itself.
- **Too small, too crowded: fold or split, never delete.** When `validate` says a view is too
  small to read or too full, fold parts into a group or split into another view. Never delete a
  boundary (a VPC, a region, a trust zone) or the part that answers the question to get under a
  limit.
- **Split instead of cramming.** When the question needs more than one picture holds, make two
  diagrams (two folders), each with its own question, and link them in your reply. A flow with
  two phases that meet at a store (build, then deploy from what was built) is two diagrams,
  split at the store. With more than about 25 parts, decide the split before the first
  `validate`, not after it refuses.
- **Short words.** Titles, descriptions and labels have limits too: say less, more precisely.

An incomplete diagram that passes is better than a complete one that is chaotic. Leave out what
does not fit, and **say what you left out**: in your reply, name each part, line or question you
did not draw, and why.

## Kinds of picture

`picture:` at the top of the file says which kind the diagram is. Choose from the question:

| The question is about…                                                     | Write                    |
| -------------------------------------------------------------------------- | ------------------------ |
| who calls whom and in what order: a request, a pipeline, a failure         | nothing (a flow picture) |
| where things live and the ways in: networks, subnets, a platform, a module | `picture: deployment`    |

A **deployment picture** is drawn differently, and is written a little differently:

- **The groups carry the picture.** Every network, subnet, cluster, plan or account the code
  declares is a group with its `type:`; parts sit in the one that holds them. Keep them all: the
  picture is about where things are.
- **Each way in or out is one story**, and each story is a _route_ with its own colour from end
  to end: "How does the internet reach the app through the central gateway?", "How does
  on-premises traffic reach it?", "How does the app reach its data?", "Where does telemetry
  go?". A line no story sends along is drawn quiet grey, so give every line that matters to a
  reader a route.
- **A route's steps need no caption.** A reader sees the path at once; write `say:` only where
  the step says something the picture can't (a limit, a policy, what happens on failure). The
  `answer:` is always written.
- **The point of focus** is the part most routes end at (the app, usually): it sits in the warm
  panel near the middle. Make the routes end where they really end.
- **A blocked way in** is a line marked `failure: true` ("No direct access"); a standby path is
  `standby: true`. Neither is a route.
- **Keep the composition.** Once the picture looks right, `mogram arrange <file>` writes its
  floor plan into the file (`arrangement:`), so an edit or another version of mogram leaves it as
  it is. Never write or edit `arrangement:` by hand.

## The opening view

- **The few things that matter** in the first view: the entry point, the parts on the main
  path, the store that matters, the boundary the question turns on.
- More than that goes into groups that start closed: `views:` with `collapsed:`. The first view
  written is how the diagram opens; a reader opens groups in place, and playing a story opens
  the groups its steps need by itself.
- Deep nesting is fine (cloud, region, network, zone, subnet) as long as it starts closed.
- Leave out what no question needs: a logging library, a health endpoint, a build tool.

## Groups (`containers:`)

- Group by a boundary that means something to the question: **ownership** (a team, a
  service), **network** (a VPC, a subnet), **trust** (inside the policy boundary or not).
- One dimension. Do not nest by team, then by language, then by runtime at once.
- Give a group a `type:` when it is a real kind (`region`, `network`, `availability-zone`,
  `cluster`, `namespace`, see the container kinds in the format reference); otherwise leave it
  out (a plain box).
- **Tiers** (`type: tier`, drawn as bands) only when tiers are the point: every part sits in
  exactly one tier and the flow runs one way through them. Never as decoration.

## Layers

A layer is a concern that cuts across groups (monitoring, authentication, a planned change)
which the reader switches on and off in the legend. Give it `shown: false` so it starts off.
Never put a part or line a story uses in a layer that starts off (the command warns:
`HIDDEN_TARGET`).

## Outside the repository

`external: true` for a part outside the system being described: the user, a third-party
provider, another team's service. It is drawn quieter and the reader is told it was not
inspected. The system's own database or queue is not external just because its server or its
settings live elsewhere: the code that writes to it is what you inspected.

## Words

- **Parts are nouns**, in the system's own words: `Billing API`, `Thumbnail worker`. One to three
  words. A second line (a version, a runtime) goes in `subtitle:`.
- **Lines are verbs**: `Save note`, `Queue resize`, `Charge card`. Short; a line between two
  obviously related parts may have no label.
- `type:` is a one-word icon (`api`, `queue`, `worker`, `database`, `email`, `user`). It never
  replaces the label.

## Kinds of line

Every line has a `kind:`: what crosses it. The kind decides how the line is drawn, so the
picture's legend is generated and the same in every diagram.

| Drawn  | Means                                 | Kinds                                                                                        |
| ------ | ------------------------------------- | -------------------------------------------------------------------------------------------- |
| solid  | waits: the caller waits for an answer | `request`, `response`, `read`, `write`, `authenticate`                                       |
| dashed | hands off: the sender does not wait   | `publish`, `deliver`, `acknowledge`, `replicate`                                             |
| dotted | standing: a rule, a need or a watch   | `provision` (a step can send along it), `depend`, `permit`, `observe` (never carry an event) |

- Colour comes from the kind too: calls blue, stored data teal, handoffs amber, copies violet,
  `authenticate` olive green, standing lines grey. A red line is a failure path (`failure: true`)
  and nothing else, so mark only a line that carries traffic because something went wrong: a
  check every run makes is an ordinary `read`, even when its answer may be bad.
- Choose by what crosses the line, not by what is at its end: reading from a cache is a `read`,
  as reading from a database is. Choose by what the code does, not by how it should look. A queue's producer `publish`es; the
  queue `deliver`s to its consumer; the consumer `acknowledge`s back.
- The answer to a request comes back along the same line as a `reply:` in a story. Do not draw
  a second line for it.
- Two different things between the same two parts are two lines (a `request` and the `permit`
  that allows it).
- Direction is the direction of the action: `api → db` with `kind: read` means the API reads.

## Never write

| Do not write                                            | Why                                                                                                     |
| ------------------------------------------------------- | ------------------------------------------------------------------------------------------------------- |
| `layout:` or any coordinates                            | Mogram arranges every diagram the same way from the file. A pin is only for when a person asks for one. |
| `theme:`, `nodes:`, `page:`, `background:`              | One visual language: every diagram looks like the same product.                                         |
| `legend:` labels                                        | The legend is generated from what the diagram uses.                                                     |
| `step:` badges on parts or lines                        | Order is told by stories, not by numbers on the picture.                                                |
| `color:`, `style:`, `line:`, `width:` on lines or parts | The look comes from `kind:` and evidence; a colour means nothing to the reader.                         |
| `flow:`, `traffic:` on lines                            | Motion comes only from story steps; nothing moves at rest.                                              |

Old files may contain these; they still read. When you update such a file, leave them unless
the person asks you to remove them.

## A whole example

```yaml
mogram: 1
id: uploads
name: Photo uploads
description: How an uploaded photo is stored and how its thumbnail is made.

sources:
  upload: { path: api/upload.py, symbol: upload_photo, lines: 8-30, status: implemented }
  resize: { path: worker/resize.py, symbol: handle, lines: 5-41, status: implemented }
  deploy: { path: deploy/compose.yaml, section: services, status: declared }

containers:
  thumbnails: { label: Thumbnail service, source: deploy }

components:
  user: { type: user, label: User, external: true }
  api: { type: api, label: Upload API, source: upload }
  bucket: { type: storage, label: Photo bucket, external: true, source: upload }
  jobs: { type: queue, label: Resize jobs, in: thumbnails, source: upload }
  worker: { type: worker, label: Resize worker, in: thumbnails, source: resize }
  metrics: { type: monitor, label: Metrics, source: deploy }

connections:
  send-photo: { from: user, to: api, kind: request, label: Upload photo, source: upload }
  store: { from: api, to: bucket, kind: write, label: Store original, source: upload }
  queue-resize: { from: api, to: jobs, kind: publish, label: Queue resize, source: upload }
  take: { from: jobs, to: worker, kind: deliver, label: Deliver job, source: resize }
  save-thumb: { from: worker, to: bucket, kind: write, label: Store thumbnail, source: resize }
  done: { from: worker, to: jobs, kind: acknowledge, label: Acknowledge, source: resize }
  scrape: { from: metrics, to: worker, kind: observe, source: deploy }

layers:
  monitoring: { label: Monitoring, members: [metrics, scrape], shown: false }

views:
  overview: { collapsed: [thumbnails] }
```

Four things show at first: the user, the API, the bucket and the closed thumbnail service. The
queue and worker are one click away, and metrics appear when a reader switches monitoring on.
The bucket is external (a cloud service) but still cites the code that uses it.
