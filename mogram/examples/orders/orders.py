"""A synthetic service. Effects are recorded as tuples for deterministic testing."""


def submit(events, publish_ok=True):
    events.append(("client", "api", "submit"))
    events.append(("api", "db", "commit"))
    events.append(("api", "queue", "publish"))
    events.append(("queue", "api", "accepted" if publish_ok else "error"))
    # This example deliberately has no transactional outbox or recovery job.
    events.append(("api", "client", "201"))
    return 201


def process_one(events, mail_ok=True):
    # Called by the test harness for one successfully published item.
    events.append(("queue", "worker", "deliver"))
    events.append(("worker", "mail", "send"))
    events.append(("mail", "worker", "accepted" if mail_ok else "error"))
    if mail_ok:
        events.append(("worker", "queue", "ack"))
        return True
    # The queue's retry policy is outside this repository.
    return False
