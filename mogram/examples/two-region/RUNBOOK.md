# Ledger service: regional failover runbook

## Topology

The ledger API runs in two regions. East is the primary: its API serves all traffic and its database accepts writes. West is the standby: its database is a read-only replica fed by asynchronous replication from east, and its API serves no traffic.

## Detection

The health monitor probes the east API every 10 seconds. After three failed probes it pages the on-call operator. The monitor changes no routing and promotes nothing.

## Failover

Failover is a manual decision.

1. The on-call operator confirms that east is unavailable and approves promotion.
2. Only then: promote the west database so that it accepts writes.
3. Only then: switch the traffic router to west.

Nothing in this procedure runs before step 1.

## Writes in flight

Replication is asynchronous. This runbook does not establish what happened to writes that east accepted and had not yet replicated when it became unavailable. Do not assume they were kept, and do not assume they were lost. Reconcile after recovery.

## Recovery

Recovery is a separate procedure. The operator starts it once east is healthy again.

1. Rebuild the east database as a read-only replica of west.
2. Wait until it has caught up.

Traffic stays on west. Returning the primary role to east is a planned change and is not part of this runbook.
