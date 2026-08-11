.PHONY: bootstrap format analyze test check run

bootstrap:
	./scripts/bootstrap.sh

format:
	dart format lib test

analyze:
	flutter analyze --fatal-infos

test:
	flutter test

check:
	dart format --output=none --set-exit-if-changed lib test
	flutter analyze --fatal-infos
	flutter test

run:
	flutter run
