# Changelog

All notable changes to this project are documented here. The project follows Semantic Versioning for public releases.

## [Unreleased]

### Planned

- persistent local source of truth;
- durable outbox/inbox synchronization;
- authenticated remote transport;
- reconnect/conflict integration coverage.

## [1.0.0] - 2026-08-11

### Added

- mission-control entry surface;
- command-center operational overview;
- incident detail timeline and impact metrics;
- custom-painted mesh visualization;
- feature-first domain/data/presentation boundaries;
- domain-owned `CommandRepository` contract;
- deterministic scenario repository with cache-first and refresh semantics;
- sealed `Result<T>` success/failure transport;
- immutable outward command-center state;
- tests for use-case routing, controller failure behavior, cache identity, and injected time;
- application smoke coverage and incident interaction widget tests;
- tappable topology incidents, metric drill-downs, visible refresh feedback, and operator-session details;
- incident acknowledgement/copy actions and session-only field-directive staging;
- architecture ADRs, contribution guide, issue forms, pull-request template, CI, and tagged release workflow.

