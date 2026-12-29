# Composition: what to show

Every visible thing must help answer the diagram's questions. Mogram places, routes and styles
everything; your choices are what is in the picture, how it is grouped, and what it is called.

## The opening view

- **Four to eight concepts** in the first view: the entry point, the parts on the main path,
  the store that matters, the boundary the question turns on.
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

- Choose by what the code does, not by how it should look. A queue's producer `publish`es; the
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
