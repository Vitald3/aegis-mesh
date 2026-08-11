<div align="center">
  <img src="docs/assets/readme/aegis-hero.svg" alt="AEGIS Mesh — offline-first crisis intelligence" width="100%" />

  <br />

  # AEGIS Mesh

  **Offline-first crisis intelligence and emergency coordination for degraded-network environments.**

  [![Flutter](https://img.shields.io/badge/Flutter-3.44.7-02569B?logo=flutter&logoColor=white)](https://flutter.dev/)
  [![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)](https://dart.dev/)
  [![Architecture](https://img.shields.io/badge/architecture-feature--first%20clean-111827)](docs/ARCHITECTURE.md)
  [![CI](https://github.com/Vitald3/aegis-mesh/actions/workflows/ci.yml/badge.svg)](https://github.com/Vitald3/aegis-mesh/actions/workflows/ci.yml)
  [![License](https://img.shields.io/badge/license-Apache--2.0-6B7280)](LICENSE)

  [Architecture](docs/ARCHITECTURE.md) · [Engineering notes](docs/ENGINEERING_NOTES.md) · [Contributing](CONTRIBUTING.md) · [Changelog](CHANGELOG.md)
</div>

---

## The problem

Emergency-response software cannot treat connectivity as a constant. Field teams may operate with intermittent links, stale telemetry, delayed acknowledgements, and partial infrastructure failure while decisions still need to be made.

**AEGIS Mesh** explores a mobile command surface built around that constraint. The current client presents an operational picture of active incidents, responder capacity, mesh health, impact metrics, and decision timelines while keeping the domain isolated from Flutter and infrastructure concerns.

<table>
  <tr>
    <td width="50%"><img src="docs/assets/readme/command-center.svg" alt="AEGIS command center preview" /></td>
    <td width="50%"><img src="docs/assets/readme/incident-detail.svg" alt="AEGIS incident detail preview" /></td>
  </tr>
</table>

> The repository currently uses a deterministic local scenario repository. Persistent local storage, network synchronization, encrypted data, and background reconciliation are intentionally tracked as infrastructure milestones rather than represented as completed functionality.

## Engineering principles

- **Feature-first boundaries** — code is organized around product capabilities rather than framework categories.
- **Dependency inversion** — domain contracts define what the application needs; adapters satisfy those contracts.
- **Pure Dart domain** — entities, repository interfaces, and use cases do not import Flutter.
- **Explicit state transitions** — a feature-local controller exposes immutable state and retains the last valid snapshot during failed refreshes.
- **Deterministic infrastructure** — the scenario adapter injects time and latency, making cache behavior reproducible under test.
- **Small dependency surface** — no state-management or DI framework is required to understand the dependency graph.
- **Custom rendering** — topology visualization is rendered with `CustomPainter`, keeping the visual layer lightweight and controllable.

## Architecture

```mermaid
flowchart LR
  subgraph App[Application Boundary]
    Scope[AppScope / Composition Root]
  end

  subgraph Presentation[Presentation]
    Page[CommandCenterPage]
    Controller[CommandCenterController]
    Painter[MeshMap / CustomPainter]
  end

  subgraph Domain[Domain — Pure Dart]
    UseCase[LoadCommandSnapshot]
    Contract[CommandRepository]
    Entities[CommandSnapshot + Incident]
  end

  subgraph Data[Data]
    Adapter[ScenarioCommandRepository]
    Cache[(In-memory cache)]
  end

  Scope --> Controller
  Scope --> Adapter
  Page --> Controller
  Page --> Painter
  Controller --> UseCase
  UseCase --> Contract
  Contract -. implemented by .-> Adapter
  Adapter --> Cache
  UseCase --> Entities
  Painter --> Entities

  classDef domain fill:#0f3d2e,stroke:#96f7c5,color:#f2f8f5;
  classDef presentation fill:#102a33,stroke:#5ee7f2,color:#f2f8f5;
  classDef data fill:#302719,stroke:#ffcf6e,color:#f2f8f5;
  classDef app fill:#251d31,stroke:#c4a7ff,color:#f2f8f5;
  class UseCase,Contract,Entities domain;
  class Page,Controller,Painter presentation;
  class Adapter,Cache data;
  class Scope app;
```

The dependency rule is intentionally asymmetric:

```text
Presentation ───────► Domain ◄─────── Data
                           ▲
                           │
                       Contracts
```

The domain never imports the data layer or Flutter. Concrete dependencies are assembled once at the application boundary.

For the full rationale, boundaries, state lifecycle, and production evolution path, see [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

## Request flow

```mermaid
sequenceDiagram
  autonumber
  participant UI as CommandCenterPage
  participant C as CommandCenterController
  participant U as LoadCommandSnapshot
  participant R as CommandRepository
  participant A as ScenarioCommandRepository

  UI->>C: load(refresh: false)
  C->>C: state = loading
  C->>U: call(forceRefresh: false)
  U->>R: loadSnapshot()
  R->>A: implementation dispatch
  A-->>U: Result<CommandSnapshot>
  U-->>C: Result<CommandSnapshot>
  alt success
    C->>C: state = ready(snapshot)
  else failure
    C->>C: state = failure(previousSnapshot, error)
  end
  C-->>UI: notifyListeners()
```

## Project structure

```text
lib/
├── app/
│   └── aegis_app.dart
├── core/
│   ├── di/                  # Composition root
│   ├── error/               # Cross-cutting application errors
│   ├── result/              # Result<T> success/failure transport
│   ├── theme/               # Visual system
│   └── widgets/             # Shared UI primitives
└── features/
    ├── command_center/
    │   ├── data/            # Repository adapters
    │   ├── domain/          # Entities, contracts, use cases
    │   └── presentation/    # Controller, page, feature widgets
    ├── incident_detail/
    │   └── presentation/
    └── mission_control/
        └── presentation/

test/
├── app_smoke_test.dart       # Boot/navigation smoke coverage
└── features/                 # Controller, repository and interaction tests
```

## Current capabilities

| Area | Current implementation |
| --- | --- |
| Operational picture | Incident list, critical filter, responder/mesh detail sheets, visible refresh state |
| Incident intelligence | Severity, affected population, assigned units, link quality, decision timeline, acknowledgement and copy actions |
| Data access | Domain-owned repository contract with deterministic local adapter |
| Cache semantics | Cache-first load + explicit refresh |
| Failure handling | Typed `Result<T>` boundary and refresh failure state that can retain stale data |
| Visualization | Custom-painted mesh/topology surface with tappable incident nodes |
| Dependency assembly | Explicit composition root through `AppScope` |
| Local command staging | Field directives can be queued in-session with an explicit non-durable boundary |
| Verification | Unit tests plus application smoke and incident-interaction widget coverage |

## Offline-first evolution

AEGIS is structured so the current local adapter can be replaced without moving infrastructure concerns into widgets or domain objects.

```mermaid
flowchart LR
  UI[Presentation] --> UC[Use cases]
  UC --> CR[CommandRepository]
  CR --> L[(Local DB\nsource of truth)]
  CR --> O[(Outbox)]
  O --> S[Sync worker]
  S <--> API[Remote API]
  API --> I[(Inbox / revisions)]
  I --> L
```

The next infrastructure step is not "add an HTTP client". It is to define synchronization semantics: local source of truth, idempotent commands, retry budgets, server revisions, and conflict policy per aggregate. See [ADR-0002](docs/adr/0002-offline-first-boundary.md).

## Getting started

### Prerequisites

- Flutter **3.44.x** stable
- Dart version bundled with that Flutter release
- Git

Platform runners for Android, iOS, web, macOS, Windows, and Linux are versioned in the repository, so no regeneration step is required after cloning:

```bash
git clone https://github.com/Vitald3/aegis-mesh.git
cd aegis-mesh
flutter pub get
flutter run
```

Or use the Makefile after resolving dependencies:

```bash
make check
make run
```

## Quality gates

Local checks:

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test
```

GitHub Actions runs the same format, analysis, and test gates for pushes and pull requests. Tagged releases additionally produce an Android APK in CI.

## Release

The repository is prepared for semantic tags. The first public release is documented in [`docs/releases/v1.0.0.md`](docs/releases/v1.0.0.md).

```bash
git tag -a v1.0.0 -m "AEGIS Mesh v1.0.0"
git push origin v1.0.0
```

The release workflow builds the Android artifact from the committed Android runner and creates or updates the matching GitHub Release.

## Roadmap

- [ ] Drift/SQLite local source of truth with migrations
- [ ] Durable outbox/inbox synchronization protocol
- [ ] REST or gRPC transport adapter with idempotency keys
- [ ] Conflict-resolution policy and server revision tracking
- [ ] Background synchronization with network/battery constraints
- [ ] Structured logging, tracing, and crash diagnostics
- [ ] Authentication, RBAC, and signed field directives
- [ ] Golden tests and offline → reconnect integration tests
- [ ] Accessibility semantics, dynamic text audit, and localization

## Design decisions

Architecture decisions are documented independently from implementation details:

- [ADR-0001 — Feature-first clean architecture](docs/adr/0001-feature-first-clean-architecture.md)
- [ADR-0002 — Offline-first repository boundary](docs/adr/0002-offline-first-boundary.md)

## Contributing

Contributions should preserve the dependency rule and include tests for behavior changes. Start with [`CONTRIBUTING.md`](CONTRIBUTING.md) and use the issue/PR templates provided under `.github/`.

## License

Licensed under the [Apache License 2.0](LICENSE).
