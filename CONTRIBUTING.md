# Contributing to AEGIS Mesh

Thanks for taking the time to contribute.

## Development setup

```bash
git clone <repository-url>
cd aegis-mesh
./scripts/bootstrap.sh
```

Before opening a pull request, run:

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test
```

## Architecture rules

1. Domain code must not import Flutter or concrete data adapters.
2. Repository contracts are owned by the domain feature that requires them.
3. Concrete dependencies are assembled at the application boundary.
4. Cross-feature code should not move into `core/` until it is genuinely shared.
5. Behavior changes require tests at the narrowest meaningful boundary.
6. Infrastructure failures must be translated before they cross domain-facing repository contracts.

## Pull requests

Keep pull requests focused. Describe the behavior being changed, the architectural impact, and how it was verified. Screenshots are expected for user-visible changes.

Use Conventional Commit-style subjects where practical:

```text
feat(command-center): add incident filtering
fix(sync): preserve queued directive after retry
refactor(domain): isolate incident prioritization policy
test(command-center): cover refresh failure state
docs(architecture): document repository boundary
ci: add tagged Android release workflow
```

## Adding dependencies

Every new runtime dependency should solve a specific problem that is harder or riskier to maintain locally. Explain the trade-off in the pull request. Avoid introducing packages solely to replace a few lines of stable framework code.

## Issues

Use the repository issue forms for bugs and proposals. Security-sensitive reports should follow [`SECURITY.md`](SECURITY.md) instead of being filed publicly.
