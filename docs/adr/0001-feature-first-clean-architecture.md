# ADR-0001: Feature-first clean architecture

- **Status:** Accepted
- **Date:** 2026-08-11

## Context

The client needs UI, application behavior, and infrastructure to evolve at different rates. Organizing the entire repository by framework category (`screens/`, `models/`, `services/`) makes feature ownership diffuse and often allows infrastructure dependencies to leak into business behavior.

## Decision

Organize code by product feature. Inside a feature, use `presentation`, `domain`, and `data` only where those boundaries are needed.

The domain owns repository interfaces and use cases. Data implementations depend inward on those contracts. Flutter remains in presentation/application code.

## Consequences

- feature changes are localized;
- domain tests do not require Flutter UI construction;
- infrastructure can be replaced behind stable contracts;
- small features can remain small instead of being forced into global layer folders;
- contributors must actively protect the dependency direction during review.
