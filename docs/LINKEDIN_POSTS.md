# LinkedIn launch series

Replace `https://github.com/Vitald3/aegis-mesh` with the public repository URL after publishing. Use an actual screen recording or device screenshots with the launch post.

## Post 1 — Launch

What should a crisis-response client do when the network disappears?

I built **AEGIS Mesh** around that constraint: an offline-first crisis intelligence client in Flutter for teams operating under degraded connectivity.

The interesting part wasn't adding more screens. It was deciding where the system boundaries should live.

The current architecture uses:

→ feature-first Clean Architecture  
→ a pure-Dart domain layer  
→ repository contracts owned by the domain  
→ explicit dependency composition  
→ immutable outward UI state  
→ cache-first reads and explicit refresh semantics  
→ deterministic infrastructure through an injected clock  
→ custom `Canvas` rendering for the mesh topology

One rule shaped the codebase:

**Flutter is the delivery mechanism. The domain should not need to know that Flutter exists.**

The repository also documents what is *not* implemented yet. Durable persistence and synchronization are the next infrastructure milestone, because offline-first is a consistency problem—not a boolean called `isOffline`.

Code + architecture: [GitHub URL]

#Flutter #Dart #SoftwareArchitecture #MobileEngineering #CleanArchitecture #SystemDesign

---

## Post 2 — Domain boundaries

A small architecture decision that prevents a lot of Flutter codebases from becoming expensive later:

**Put the repository interface where the requirement lives, not where the implementation lives.**

In AEGIS Mesh, `CommandRepository` belongs to the domain layer.

The domain says:

> I need to load the current command snapshot and I need an explicit refresh capability.

It does not say:

> Give me SQLite.  
> Give me REST.  
> Give me Firebase.  
> Give me a specific caching package.

The data layer implements that capability. Today it is a deterministic local scenario adapter. Later it can be SQLite + outbox + remote synchronization without changing the use-case contract.

Dependency direction:

`Presentation → Domain ← Data`

This is the part of Clean Architecture I care about most: **the direction of policy ownership**, not the number of folders.

Architecture notes: [GitHub URL]

#Flutter #Dart #CleanArchitecture #SoftwareDesign #DependencyInversion

---

## Post 3 — Offline-first

Offline-first is not:

`if (!internet) loadCachedJson();`

For a field application, the harder questions begin when the connection returns.

What happens to commands created offline?  
Can a retry create the same directive twice?  
Which state wins after a conflict?  
Can queued work survive process termination?  
How do you know which server revision you reconciled?

That is why the next AEGIS Mesh infrastructure layer is designed around:

→ local database as the read source of truth  
→ durable outbox for offline commands  
→ stable client-generated IDs  
→ idempotent retries  
→ explicit server revisions  
→ conflict policy per aggregate  
→ observable sync state

The Flutter UI is the easy part of this problem.

The system design is deciding what "correct" means while every copy of the data can temporarily disagree.

ADR: [GitHub URL]

#OfflineFirst #Flutter #DistributedSystems #SystemDesign #MobileArchitecture

---

## Post 4 — State management

I deliberately did not start AEGIS Mesh by choosing a state-management framework.

I started by defining the state transition I needed.

For the command center:

`idle → loading → ready`  
`              ↘ failure`

And one important rule:

**a failed refresh must not destroy the last valid operational snapshot.**

The controller therefore exposes an immutable `CommandCenterState` and keeps its mutable state private. On refresh failure, the client can represent:

- the last known snapshot;
- the fact that refresh failed;
- the error that caused it.

That behavior can be implemented with `ChangeNotifier`, Riverpod, Bloc, or another mechanism.

The framework is replaceable. The state model is the design decision.

Code: [GitHub URL]

#Flutter #StateManagement #SoftwareArchitecture #Dart #MobileDevelopment
