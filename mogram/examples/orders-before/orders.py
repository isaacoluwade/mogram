"""A synthetic service. Effects are recorded as tuples for deterministic testing."""


def submit(events, mail_ok=True):
    events.append(("client", "api", "submit"))
    events.append(("api", "db", "commit"))
    events.append(("api", "mail", "send"))
    events.append(("mail", "api", "accepted" if mail_ok else "error"))
    # The order has already committed. Receipt failure does not undo it.
    events.append(("api", "client", "201"))
    return 201
