# Publishing AEGIS Mesh on GitHub

This guide assumes the public repository will be named `aegis-mesh`.

## 1. Before the first push

Install Flutter stable 3.44.x and run:

```bash
./scripts/bootstrap.sh
dart format lib test
flutter analyze --fatal-infos
flutter test
```

Do not publish a green CI badge or claim local verification until these commands pass on your machine or GitHub Actions.

## 2. Create the GitHub repository

Create a **public** repository named `aegis-mesh` with no generated README, license, or `.gitignore` because those files already exist here.

Recommended repository description:

> Offline-first crisis intelligence and emergency coordination client built with Flutter and clean architectural boundaries.

Recommended topics:

```text
flutter
dart
clean-architecture
offline-first
mobile-architecture
system-design
crisis-management
custom-painter
```

## 3. Publish with a real, reviewable commit sequence

Do not backdate commits or manufacture months of fake development history. A clean public history can still look natural by committing the actual repository concerns separately as you publish them.

From a clean extracted directory:

```bash
git init
git branch -M main
```

### Commit 1 — application foundation

```bash
git add pubspec.yaml analysis_options.yaml .gitignore Makefile scripts lib
git commit -m "feat: establish AEGIS Mesh application foundation"
```

### Commit 2 — behavioral verification

```bash
git add test
git commit -m "test(command-center): cover state and repository boundaries"
```

### Commit 3 — architecture and repository documentation

```bash
git add README.md docs/ARCHITECTURE.md docs/ENGINEERING_NOTES.md docs/README.md docs/adr
git commit -m "docs: document architecture and offline-first boundary"
```

### Commit 4 — open-source project metadata

```bash
git add LICENSE NOTICE CONTRIBUTING.md SECURITY.md CHANGELOG.md .github/ISSUE_TEMPLATE .github/pull_request_template.md .github/dependabot.yml
git commit -m "chore(repo): add contribution and maintenance metadata"
```

### Commit 5 — CI and release automation

```bash
git add .github/workflows docs/releases
git commit -m "ci: add quality gates and tagged Android releases"
```

### Commit 6 — launch assets

```bash
git add docs/assets docs/LINKEDIN_POSTS.md docs/PUBLISHING.md
git commit -m "docs: add launch assets and publishing guide"
```

Each commit corresponds to files that genuinely exist and a distinct repository concern. The goal is readable history, not simulated age.

## 4. Connect the remote

```bash
git remote add origin git@github.com:<YOUR_GITHUB_USERNAME>/aegis-mesh.git
git push -u origin main
```

HTTPS alternative:

```bash
git remote add origin https://github.com/<YOUR_GITHUB_USERNAME>/aegis-mesh.git
git push -u origin main
```

## 5. Verify CI

Open **Actions → CI** and confirm that formatting, `flutter analyze`, and `flutter test` pass.

If bootstrap-generated platform files expose an SDK-specific issue locally, fix that in a new commit rather than rewriting the initial history.

## 6. Create v1.0.0

After CI is green:

```bash
git tag -a v1.0.0 -m "AEGIS Mesh v1.0.0"
git push origin v1.0.0
```

The `release.yml` workflow builds an Android APK and creates or updates the matching GitHub Release. Review the generated release description and use `docs/releases/v1.0.0.md` as the curated release body if you prefer manual notes.

## 7. GitHub profile presentation

- pin `aegis-mesh` in your GitHub profile;
- use the hero image from `docs/assets/readme/aegis-hero.svg` as the repository social preview if GitHub accepts the format after conversion; otherwise export it to PNG;
- add a real 15–30 second screen recording to the first LinkedIn post;
- once the repository URL is final, replace `[GitHub URL]` in `docs/LINKEDIN_POSTS.md`;
- add the repository to the LinkedIn **Featured** section.

## 8. Do not do this

Avoid backdating commits, inventing contributors, fake issue traffic, fake stars, fake production users, or claims that persistence/synchronization are already implemented. Strong architecture is more credible when the scope boundary is explicit.
