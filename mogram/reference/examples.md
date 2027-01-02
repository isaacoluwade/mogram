# The examples

Each folder in [examples/](../examples/) is a complete diagram that passes every check, with the
files its sources cite beside it. Start from the closest one; copy its shape, never its facts.

**[http-app](../examples/http-app/mogram.yaml)**: the smallest useful diagram. One request, one
write, one reply with an outcome, every claim pointing at lines of `app.py`. Copy the shape of
`sources:` and of a story written as a map (`title`, `answer`, `steps`). It has no failure story
only because its code has no failure branch; yours probably does.

**[orders](../examples/orders/mogram.yaml)**: an API that commits, then hands work to a queue
and a worker. Copy the closed group in `views:`, the publish, deliver and acknowledge lines, a
failure that marks one line `failed` rather than a part `down`, `illustrative: true` where the
worker and the response can interleave, and answers that state a limit as a fact. Do not copy
its outcomes into another system: each comes from its own code.

**[orders-before](../examples/orders-before/mogram.yaml)**: the same service before the queue,
with the same names for what did not change. Compare the two with
`mogram diff examples/orders-before examples/orders` to see what an update's diff looks like.

**[two-region](../examples/two-region/mogram.yaml)**: a failover drawn from a runbook alone, so
every source is `documented`. Copy the `choices:` step where only a person decides, lines that
start `show: hidden` and appear during recovery, and captions that say what the runbook does
not establish (writes in flight) without drawing it. Do not copy `set:` of several parts at once
for an ordinary request story.

**[scaling](../examples/scaling/mogram.yaml)**: copies and readiness from `autoscaling.yaml`,
every source `declared`. Copy `scale:` on the part and `copies:` with `ready:` in steps, and the
answer that says the pace is for reading. Do not give steps durations that look like real
start-up times.

**[aws-multi-az](../examples/aws-multi-az/mogram.yaml)**: deep cloud nesting (cloud, region,
VPC, zones, subnets) that opens with the VPC closed, provider icons as `type:`, and monitoring
as a layer that starts off. Copy the nesting and the closed opening view. Do not copy its lack
of `sources:`: it is a reference design, not drawn from a repository, and yours must cite what
you read. Its `card:` texts are fine for a reference design; in a repository diagram, say only
what a source shows.

**[shop-platform](../examples/shop-platform/mogram.yaml)**: a deployment picture (`picture:
deployment`) drawn from Terraform alone, so every source is `declared`. Copy the groups for every
network and subnet the code declares, one story per way in or out (shoppers, staff, the payment
that leaves the VPC, the logs), steps with no caption where the path says it all and one caption
where it says something the path can't, and the `arrangement:` that `mogram arrange` wrote once
the picture looked right. Do not copy its parts into another platform: each comes from its own
configuration.
