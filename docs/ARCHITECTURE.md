# Architecture

## 1. Objective

AEGIS Mesh uses feature-first Clean Architecture to keep product behavior stable while infrastructure and delivery mechanisms evolve. The architecture is intentionally small: each boundary must have a concrete reason to exist.

## 2. Dependency rule

```mermaid
flowchart LR
  P[Presentation] --> D[Domain]
  X[Data] --> D
  A[Application / Composition Root] --> P
  A --> X
```

The domain owns entities, use cases, and repository contracts. It imports neither Flutter nor concrete persistence/network code.

`CommandRepository` therefore belongs to `domain/repositories`. `ScenarioCommandRepository` is a data-layer implementation. `AppScope` is the composition root that decides which implementation the application receives.

## 3. Feature topology

```text
lib/
├── app/
├── core/
│   ├── di/
│   ├── error/
│   ├── result/
│   ├── theme/
│   └── widgets/
└── features/
    ├── command_center/
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    ├── incident_detail/
    └── mission_control/
```

`core/` is deliberately narrow. A type belongs there only when it is truly cross-cutting; feature-specific abstractions remain inside their feature.

## 4. State model

`CommandCenterController` exposes a read-only `CommandCenterState`. Consumers cannot directly mutate controller fields.

```mermaid
stateDiagram-v2
  [*] --> idle
  idle --> loading: initial load
  loading --> ready: success
  loading --> failure: failure
  ready --> loading: refresh
  failure --> loading: retry
  loading --> failure: refresh failed\nretain previous snapshot
```

A refresh can keep the last valid snapshot while the status moves through `loading` or `failure`. This avoids forcing the UI into an empty state when fresh data cannot be obtained.

## 5. Repository semantics

The repository contract expresses two distinct intents:

- `loadSnapshot()` — cache-first read;
- `refreshSnapshot()` — explicitly rebuild/re-fetch current data.

The current `ScenarioCommandRepository` is deterministic and injects both time and simulated latency. That makes cache and timestamp behavior reproducible in tests.

The adapter is intentionally replaceable. A persistent implementation should keep the same domain contract while introducing local storage, outbox/inbox processing, network transport, and conflict resolution internally.

## 6. Result boundary

`Result<T>` transports asynchronous success/failure without leaking HTTP status codes, database exceptions, or platform-specific error types into callers.

Infrastructure adapters should translate low-level failures into stable application/domain failures before crossing the repository boundary. The current local adapter has no external IO failure mode, while controller failure behavior is verified using a test repository.

## 7. Composition root

Concrete dependencies are assembled in `AppDependencies.bootstrap()` and exposed through `AppScope`.

This keeps object construction outside feature widgets. Introducing a DI library later should not move dependency ownership away from this application boundary.

## 8. Rendering

`MeshMap` and the mission-control background use `CustomPainter` rather than bitmap assets. This gives direct control over topology primitives, scaling, and future animation without coupling domain objects to a mapping SDK.

A geospatial SDK can later replace the renderer without changing command-center use cases or repository contracts.

## 9. Offline-first target architecture

```mermaid
flowchart TB
  UI[Presentation] --> U[Use cases]
  U --> R[Repository contract]
  R --> DB[(Local DB — source of truth)]
  R --> OUT[(Outbox)]
  OUT --> SW[Sync worker]
  SW --> NET[Authenticated transport]
  NET <--> API[Remote API]
  API --> IN[(Inbox / server revisions)]
  IN --> DB
  DB --> R
```

Production synchronization should define:

1. local source-of-truth ownership;
2. durable command IDs and idempotency keys;
3. retry/backoff budgets;
4. server revision or vector semantics;
5. per-aggregate conflict rules;
6. observability around queued, rejected, and reconciled commands.

See [ADR-0002](adr/0002-offline-first-boundary.md).

## 10. Testing strategy

Current tests focus on boundaries where regressions would be architectural rather than visual:

- use-case routing between cached and forced refreshes;
- controller success/failure transitions;
- preservation of a previous snapshot after refresh failure;
- repository cache identity;
- deterministic timestamps through an injected clock.

The next testing layer should add golden tests for critical visual states and integration tests for offline → reconnect → reconcile workflows once persistence exists.

## 11. Production hardening path

- persistent encrypted local storage and migrations;
- authenticated API transport and token rotation;
- durable sync queue with idempotent commands;
- structured logs, traces, correlation IDs, and crash diagnostics;
- background execution budgets;
- RBAC and auditable field directives;
- remote configuration and feature flags;
- accessibility, localization, and dynamic-text audits;
- integration and degradation testing.
