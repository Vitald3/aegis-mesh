# ADR-0002: Offline-first repository boundary

- **Status:** Accepted
- **Date:** 2026-08-11

## Context

AEGIS is intended for degraded-network operation. A network-first repository with opportunistic caching is insufficient because field commands may be created while disconnected and remote state may arrive out of order after reconnection.

## Decision

Keep offline-first mechanics behind domain-owned repository contracts. The target adapter will use a local database as the read source of truth and a durable outbox for pending writes. Synchronization will reconcile server revisions into local state and apply conflict policy per aggregate.

The current `ScenarioCommandRepository` establishes the repository seam but does not claim to implement durable synchronization.

## Required invariants for the persistent adapter

- UI reads do not require an active network request;
- commands created offline receive stable client-generated IDs;
- retries are idempotent;
- queued writes survive process termination;
- server revision handling is explicit;
- conflict behavior is testable and aggregate-specific;
- synchronization state is observable.

## Consequences

The data layer becomes more complex, but that complexity remains outside widgets and domain entities. Integration tests must cover disconnect, process restart, reconnect, duplicate delivery, and conflict scenarios.
