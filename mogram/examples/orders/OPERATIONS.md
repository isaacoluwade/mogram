# Order service

The API commits the order before submitting receipt work to a queue. It returns HTTP 201 even if publishing fails. There is no demonstrated recovery for a failed publish. Receipt processing is independent once the queue accepts the item. A worker asks the mail provider to send the receipt and acknowledges successful processing. Provider acceptance does not establish inbox delivery. Queue redelivery settings and the provider are managed externally.

# Unconfirmed proposal

A design discussion suggested three retries and a dead-letter queue. No such policy is confirmed in the current service.
