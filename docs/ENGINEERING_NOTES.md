# Engineering Notes

## Product premise

Emergency-response software has a different failure model from a conventional connected client. Network loss, partial synchronization, stale telemetry, and delayed acknowledgements are expected operating conditions. The client architecture therefore treats degraded connectivity as a design input rather than an edge case.

## Decisions

### Domain purity

Domain entities are Dart types with no Flutter dependencies. UI framework concerns stay at the delivery boundary, which keeps business behavior portable and makes framework changes less invasive.

### Repository ownership

The domain owns `CommandRepository` because it defines the capability required by the application. Data-layer adapters conform to that contract.

### Explicit composition root

`AppScope` assembles concrete dependencies once. Feature widgets request controllers rather than constructing repositories or transports themselves.

### Immutable outward state

`CommandCenterController` keeps mutable state private and exposes only `CommandCenterState`. A consumer can observe transitions but cannot assign `status`, `snapshot`, or `error` directly.

### Refresh failure semantics

A failed refresh is different from a failed first load. If the application already has a valid snapshot, the controller retains it while exposing failure status. This makes stale-but-usable information representable without pretending it is fresh.

### Deterministic local adapter

`ScenarioCommandRepository` injects a clock and configurable latency. There is no random behavior in the data adapter, so tests can make exact assertions about timestamps and cache identity.

### Dependency budget

The current code does not require a state-management or DI framework. This is not a rejection of those tools; it keeps the core dependency graph explicit until scale creates a concrete need for automation or additional conventions.

## Deliberate non-goals of v1.0.0

The current release does **not** claim durable offline persistence, real mesh networking, background synchronization, or a production API. Those are infrastructure milestones and require explicit consistency, security, retry, and conflict semantics before implementation.

## Next technical milestones

1. local database schema and migration strategy;
2. repository adapter backed by local source of truth;
3. durable outbox and idempotent command envelope;
4. authenticated transport adapter;
5. background reconciliation and retry budget;
6. conflict policy and audit history;
7. observability and integration testing.
