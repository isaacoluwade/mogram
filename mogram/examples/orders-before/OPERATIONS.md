# Order service

The API persists an order and requests a receipt before returning HTTP 201. An email error does not roll back the order. Acceptance by the mail provider does not establish inbox delivery. The provider is managed externally.
